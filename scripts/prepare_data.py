"""Turn downloaded bird data into SQL files for the bird_distribution database.

Step 1 (species names, from the Clements / eBird taxonomy CSV):
    python scripts/prepare_data.py species Clements-v2024-Checklist.csv --us-only \
        --demo "Barn Swallow" "Sandhill Crane" "Snow Goose"
    -> writes sql/04_load_species.sql

Step 2 (migration counts, from a GBIF SIMPLE_CSV download):
    python scripts/prepare_data.py migration gbif_download.csv
    -> writes sql/06_load_migration.sql

Then:  mysql -u root -p bird_distribution < sql/04_load_species.sql
       mysql -u root -p bird_distribution < sql/06_load_migration.sql
"""
import argparse
import csv
import re
import sys
from collections import Counter

# Column names differ between taxonomy releases, so try several spellings.
NAME_COLS = ["English name", "PRIMARY_COM_NAME", "common_name", "English Name"]
SCI_COLS = ["scientific name", "SCI_NAME", "scientific_name", "Scientific name"]
CAT_COLS = ["category", "CATEGORY"]
RANGE_COLS = ["range", "Range"]
ORDER_COLS = ["order", "ORDER", "ORDER1"]
FAMILY_COLS = ["family", "FAMILY"]

US_WORDS = ("United States", "North America", "Alaska", "Texas", "California",
            "Florida", "Canada")  # rough filter; review the result by eye


def pick(row, candidates):
    for c in candidates:
        if c in row and row[c] != "":
            return row[c]
    return ""


def q(value):
    """Quote a value as a SQL string literal (or NULL)."""
    if value is None or value == "":
        return "NULL"
    return "'" + str(value).replace("\\", "\\\\").replace("'", "''") + "'"


def clean_region(name):
    """Give every state one spelling: 'Texas (TX)' and 'Texas' count as the same place."""
    name = re.sub(r"\s*\([A-Z]{2}\)$", "", name.strip())  # drop a trailing "(TX)"
    fixes = {"New York State": "New York", "Washington, D.C.": "District of Columbia"}
    return fixes.get(name, name)


def open_csv(path):
    # utf-8-sig strips the BOM that Excel-style CSVs often start with
    return open(path, newline="", encoding="utf-8-sig")


def sniff_delimiter(path):
    with open_csv(path) as f:
        header = f.readline()
    return "\t" if header.count("\t") > header.count(",") else ","


def cmd_species(args):
    demo = {n.lower() for n in args.demo}
    out, seen, kept = [], set(), 0
    with open_csv(args.csv) as f:
        for row in csv.DictReader(f, delimiter=sniff_delimiter(args.csv)):
            cat = pick(row, CAT_COLS)
            if cat and cat != "species":
                continue
            common, sci = pick(row, NAME_COLS), pick(row, SCI_COLS)
            if not common or not sci or sci in seen:
                continue
            rng = pick(row, RANGE_COLS)
            if args.us_only and not any(w in rng for w in US_WORDS):
                continue
            seen.add(sci)
            is_demo = 1 if common.lower() in demo else 0
            out.append(
                "INSERT INTO species (common_name, scientific_name, family, order_name, "
                "range_description, is_demo_species) VALUES "
                f"({q(common)}, {q(sci)}, {q(pick(row, FAMILY_COLS))}, "
                f"{q(pick(row, ORDER_COLS))}, {q(rng)}, {is_demo});"
            )
            kept += 1
    if not kept:
        sys.exit("No species rows found. Check the column names in the CSV header.")
    with open("sql/04_load_species.sql", "w", encoding="utf-8") as f:
        f.write("USE bird_distribution;\n" + "\n".join(out) + "\n")
    print(f"Wrote sql/04_load_species.sql with {kept} species")
    missing = demo - {r.split("'")[1].lower() for r in out}
    if missing:
        print("Demo names not found (check spelling or --us-only):", sorted(missing))


def cmd_migration(args):
    counts = Counter()
    with open_csv(args.csv) as f:
        # GBIF tab files are not quoted, so ignore quote characters inside place names
        delimiter = sniff_delimiter(args.csv)
        quoting = csv.QUOTE_NONE if delimiter == "\t" else csv.QUOTE_MINIMAL
        for row in csv.DictReader(f, delimiter=delimiter, quoting=quoting):
            if row.get("countryCode") not in ("US", ""):
                continue
            sci, state, month = row.get("species"), row.get("stateProvince"), row.get("month")
            if not (sci and state and month and month.isdigit()):
                continue
            counts[(sci, int(month), clean_region(state))] += 1  # one row = one observation record
    if not counts:
        sys.exit("No usable rows. Expected columns: species, stateProvince, month, countryCode.")
    lines = ["USE bird_distribution;"]
    for (sci, month, state), n in sorted(counts.items()):
        lines.append(
            "INSERT IGNORE INTO migration_record (species_id, month, region, obs_count, source) "
            f"SELECT species_id, {month}, {q(state)}, {n}, 'GBIF' "
            f"FROM species WHERE scientific_name = {q(sci)};"
        )
    with open("sql/06_load_migration.sql", "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    print(f"Wrote sql/06_load_migration.sql with {len(counts)} species/month/state rows")


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawTextHelpFormatter)
    sub = p.add_subparsers(dest="cmd", required=True)
    s = sub.add_parser("species")
    s.add_argument("csv")
    s.add_argument("--us-only", action="store_true")
    s.add_argument("--demo", nargs="*", default=[])
    s.set_defaults(fn=cmd_species)
    m = sub.add_parser("migration")
    m.add_argument("csv")
    m.set_defaults(fn=cmd_migration)
    args = p.parse_args()
    args.fn(args)


if __name__ == "__main__":
    main()
