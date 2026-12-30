"""Get every bird species seen in the US from eBird and save it as SQL.

How to run (in the terminal, from the main project folder):
    python scripts/ebird_species.py

Result: a file called sql/04_load_species.sql. Run that file in MySQL Workbench
to fill the species table.
"""
import json
import os
import urllib.request

# ---------- Settings you can change ----------
EBIRD_API_KEY = os.environ.get("EBIRD_API_KEY", "")  # set this first, see README
REGION = "US"
DEMO_SPECIES = [
    "Barn Swallow", "Sandhill Crane", "Snow Goose", "Ruby-throated Hummingbird",
    "Swainson's Hawk", "Painted Bunting", "Baltimore Oriole", "Blackpoll Warbler",
    "Purple Martin", "Bobolink",
]
OUTPUT_FILE = "sql/04_load_species.sql"
# ---------------------------------------------


def ask_ebird(path):
    """Send a request to eBird and return the answer as Python data."""
    request = urllib.request.Request(
        "https://api.ebird.org/v2" + path,
        headers={"X-eBirdApiToken": EBIRD_API_KEY},
    )
    with urllib.request.urlopen(request, timeout=60) as response:
        return json.load(response)


def sql_text(value):
    """Turn a value into text that is safe to put inside SQL (empty becomes NULL)."""
    if not value:
        return "NULL"
    value = value.replace("\\", "\\\\").replace("'", "''")
    return "'" + value + "'"


def build_sql(all_birds, region_codes):
    """Make one INSERT line for each bird. Returns the lines and the demo names found."""
    demo_names = [name.lower() for name in DEMO_SPECIES]
    lines = ["USE bird_distribution;"]
    seen_scientific_names = set()
    found_demo = set()

    for bird in all_birds:
        # Skip anything that is not a real species or was not seen in this region
        if bird.get("category") != "species":
            continue
        if bird.get("speciesCode") not in region_codes:
            continue

        common_name = bird.get("comName")
        scientific_name = bird.get("sciName")
        if not common_name or not scientific_name:
            continue
        if scientific_name in seen_scientific_names:  # no duplicates
            continue
        seen_scientific_names.add(scientific_name)

        # 1 means "one of our demo birds", 0 means "just a name in the list"
        is_demo = 0
        if common_name.lower() in demo_names:
            is_demo = 1
            found_demo.add(common_name.lower())

        lines.append(
            "INSERT INTO species (common_name, scientific_name, family, order_name, is_demo_species) "
            "VALUES ("
            + sql_text(common_name) + ", "
            + sql_text(scientific_name) + ", "
            + sql_text(bird.get("familyComName")) + ", "
            + sql_text(bird.get("order")) + ", "
            + str(is_demo) + ") "
            "ON DUPLICATE KEY UPDATE family = VALUES(family), order_name = VALUES(order_name), "
            "is_demo_species = VALUES(is_demo_species);"
        )

    missing_demo = [name for name in demo_names if name not in found_demo]
    return lines, missing_demo


def main():
    # Step 1: which species have been seen in this region?
    print("Getting the species seen in", REGION, "...")
    region_codes = set(ask_ebird("/product/spplist/" + REGION))

    # Step 2: get the name, family and order for every species
    print("Getting species details ...")
    all_birds = ask_ebird("/ref/taxonomy/ebird?fmt=json&cat=species")

    # Step 3: turn them into SQL and save the file
    lines, missing_demo = build_sql(all_birds, region_codes)
    with open(OUTPUT_FILE, "w", encoding="utf-8") as file:
        file.write("\n".join(lines) + "\n")

    print("Wrote", OUTPUT_FILE, "with", len(lines) - 1, "species")
    if missing_demo:
        print("These demo birds were not found (check the spelling):", missing_demo)


if not EBIRD_API_KEY:
    raise SystemExit("Set the EBIRD_API_KEY environment variable first")

main()
