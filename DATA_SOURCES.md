# Data sources

**GBIF (migration counts)**
GBIF.org (7 November 2026) GBIF Occurrence Download https://doi.org/10.15468/dl.2t6j77
- 2,184,539 records: United States, 2024, 10 species
- License: CC BY-NC 4.0, for non-commercial use
- State names were cleaned first (for example, "Texas (TX)" became "Texas"), and records with no state were skipped
- The raw file is 1.2 GB, so it isn't in this repo. Use the DOI to download it.

**eBird (species list)**
eBird API 2.0, Cornell Lab of Ornithology: https://ebird.org

**Species descriptions**
The text in `sql/05_species_details.sql` was drafted with AI and should be checked before anyone relies on it.
