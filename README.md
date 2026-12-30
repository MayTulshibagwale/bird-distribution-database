# Bird Distribution Database

Where do birds go through the year? This MySQL database turns 2.18 million bird records into monthly counts for every US state, so you can follow a species as it migrates.

It is the database behind an AI Bird Distribution System, a senior capstone project at Texas Tech University (Fall 2026).

## What the data shows

The state with the most Sandhill Crane records changes with the seasons. It is Florida from October to February and Wisconsin from March to September.

| Month | Top state | Records |
|---|---|---|
| January | Florida | 6,218 |
| April | Wisconsin | 7,798 |
| May | Wisconsin | 8,355 |
| September | Wisconsin | 3,433 |
| October | Florida | 2,966 |
| December | Florida | 5,176 |

```sql
SELECT month, region, records
FROM (
  SELECT m.month, m.region, m.obs_count AS records,
         RANK() OVER (PARTITION BY m.month ORDER BY m.obs_count DESC) AS rnk
  FROM migration_record m
  JOIN species s USING (species_id)
  WHERE s.common_name = 'Sandhill Crane'
) ranked
WHERE rnk = 1
ORDER BY month;
```

Counts show where people reported birds, not how many birds there are. States with more birdwatchers get more records.

## What's inside

- **1,427 species** recorded in the US, from the eBird API
- **3,589 migration rows**, one per species, month and state, for 10 birds across all 50 states and Washington, D.C.
- **2,184,539 GBIF records** from 2024, cleaned and counted in Python to make those rows

## Database design

```mermaid
erDiagram
  users ||--o{ bird_report : submits
  users ||--o{ chat_msg : asks
  users |o--o{ audit_log : "appears in"
  species |o--o{ bird_report : "is seen in"
  species ||--o{ migration_record : has
  species |o--o{ bird_image : "is predicted in"
  bird_report ||--o{ bird_image : includes
  bird_image |o--o{ chat_msg : "is attached to"
```

The database enforces these rules itself:
- A report can have at most 5 images (trigger)
- Emails can't repeat, and coordinates and months must be valid (`UNIQUE` and `CHECK`)
- Only common image file types are accepted (`ENUM`)
- Chat messages are deleted after 30 days (scheduled event)

## Set it up

You need MySQL 8.0. Run the files in the `sql` folder in order:

```bash
mysql -u root -p < sql/01_schema.sql
mysql -u root -p < sql/02_seed_users.sql
mysql -u root -p < sql/03_app_user.sql
mysql -u root -p < sql/04_load_species.sql
mysql -u root -p < sql/05_species_details.sql
mysql -u root -p < sql/06_load_migration.sql
```

Set your own password in `03_app_user.sql` first. `01_schema.sql` deletes and rebuilds these tables if they already exist.

`07_test_cases.sql` checks the rules above. Run it one block at a time, because some tests are meant to fail.

## Rebuild the data

| Script | What it does |
|---|---|
| `scripts/ebird_species.py` | Gets the US species list from eBird |
| `scripts/prepare_data.py` | Cleans a GBIF download and counts records by species, month and state |
| `scripts/ebird_reports.py` | Gets recent sample sightings from eBird |

The scripts use only Python's standard library. The eBird scripts need a free [API key](https://ebird.org/api/keygen), set as an environment variable called `EBIRD_API_KEY`.

Sample sightings aren't included here because eBird locations can include people's home addresses.

## Credits

This database was part of a team capstone project. Data sources and licenses are in [DATA_SOURCES.md](DATA_SOURCES.md).
