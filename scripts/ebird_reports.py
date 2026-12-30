"""Get recent real sightings of the demo birds from eBird and save them as SQL.

How to run (in the terminal, from the main project folder):
    python scripts/ebird_reports.py

Result: a file called load_reports.sql. Run that file in MySQL Workbench to fill
the bird_report table with sample sightings.

eBird only shares the last 30 days, so some birds may have few or no sightings
this time of year. Run it again in a different season to get others.
"""
import json
import os
import urllib.request

# ---------- Settings you can change ----------
STATES = ["US-TX", "US-NM", "US-FL", "US-NY", "US-WI", "US-CA"]
SIGHTINGS_PER_BIRD_PER_STATE = 4
DEMO_USERS = ["user1@demo.test", "user2@demo.test"]  # sightings are shared out between them
OUTPUT_FILE = "load_reports.sql"  # not committed: sightings can include home addresses
# The 10 demo birds, by scientific name
DEMO_BIRDS = [
    "Hirundo rustica", "Antigone canadensis", "Anser caerulescens",
    "Archilochus colubris", "Buteo swainsoni", "Passerina ciris",
    "Icterus galbula", "Setophaga striata", "Progne subis", "Dolichonyx oryzivorus",
]
# ---------------------------------------------


API_KEY = os.environ.get("EBIRD_API_KEY", "")  # set this first, see README
if not API_KEY:
    raise SystemExit("Set the EBIRD_API_KEY environment variable first")


def ask_ebird(path):
    """Send a request to eBird and return the answer as Python data."""
    request = urllib.request.Request(
        "https://api.ebird.org/v2" + path,
        headers={"X-eBirdApiToken": API_KEY},
    )
    with urllib.request.urlopen(request, timeout=60) as response:
        return json.load(response)


def sql_text(value):
    """Turn a value into text that is safe to put inside SQL (empty becomes NULL)."""
    if not value:
        return "NULL"
    value = str(value).replace("\\", "\\\\").replace("'", "''")
    return "'" + value + "'"


def make_insert(sighting, user_email):
    """One INSERT that skips the sighting if the same one is already in the table."""
    when = sighting["obsDt"]
    if len(when) == 10:  # date with no time
        when += " 00:00"
    # The table keeps 6 decimal places, so round to match
    sighting["lat"] = round(sighting["lat"], 6)
    sighting["lng"] = round(sighting["lng"], 6)
    count = sighting.get("howMany")
    description = "Sample sighting from eBird"
    if count:
        description += ", " + str(count) + " bird(s) counted"
    description += "."

    return (
        "INSERT INTO bird_report (user_id, species_id, entered_name, location_text, "
        "latitude, longitude, observed_at, description, status) "
        "SELECT u.user_id, s.species_id, s.common_name, "
        + sql_text(sighting.get("locName")) + ", "
        + str(sighting["lat"]) + ", " + str(sighting["lng"]) + ", "
        + sql_text(when) + ", " + sql_text(description) + ", 'approved' "
        "FROM users u JOIN species s "
        "WHERE u.email = " + sql_text(user_email)
        + " AND s.scientific_name = " + sql_text(sighting["sciName"])
        + " AND NOT EXISTS (SELECT 1 FROM bird_report r WHERE r.user_id = u.user_id "
        "AND r.species_id = s.species_id AND r.observed_at = " + sql_text(when)
        + " AND r.latitude = " + str(sighting["lat"])
        + " AND r.longitude = " + str(sighting["lng"]) + ");"
    )


def main():
    # Step 1: find the eBird code for each demo bird
    print("Looking up the demo birds ...")
    taxonomy = ask_ebird("/ref/taxonomy/ebird?fmt=json&cat=species")
    codes = {bird["sciName"]: bird["speciesCode"] for bird in taxonomy}

    # Step 2: ask for recent sightings in each state
    lines = ["USE bird_distribution;"]
    per_bird = {}
    for sci_name in DEMO_BIRDS:
        code = codes.get(sci_name)
        if not code:
            print("Not found in eBird:", sci_name)
            continue
        per_bird[sci_name] = 0
        for state in STATES:
            path = ("/data/obs/" + state + "/recent/" + code
                    + "?back=30&maxResults=" + str(SIGHTINGS_PER_BIRD_PER_STATE))
            for sighting in ask_ebird(path):
                user_email = DEMO_USERS[len(lines) % len(DEMO_USERS)]
                lines.append(make_insert(sighting, user_email))
                per_bird[sci_name] += 1

    # Step 3: save the SQL file
    with open(OUTPUT_FILE, "w", encoding="utf-8") as file:
        file.write("\n".join(lines) + "\n")

    print("Wrote", OUTPUT_FILE, "with", len(lines) - 1, "sightings")
    for sci_name, count in per_bird.items():
        print("  ", sci_name, count)


main()
