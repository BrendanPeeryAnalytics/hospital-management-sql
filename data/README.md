# Data dictionary and provenance

These aggregate tables were transcribed from figures in the saved course report. The original database was unavailable for verification; the underlying data source is unconfirmed. No patient or staff records are included.

## stays.csv

| Field | Type and unit | Definition |
| --- | --- | --- |
| days | integer, days | Whole days between recorded admission and discharge; durations 1–45 days inclusive. |
| records | integer, bed records | Number of bed records with that duration, including genuine zero-count bins. |

The 45 frequency rows sum to 1,000 bed records and 5,128 recorded days. A bed record may not represent a unique patient; missing dates were excluded in the original query. No observation period or census of beds was available, so the aggregates cannot estimate occupancy. The 45 published rows have no missing values.

## surgeries.csv

| Field | Type and unit | Definition |
| --- | --- | --- |
| category | text, category label | Surgery category as displayed in the original report. |
| records | integer, surgery records | Number of surgery records in that category. |

Only the ten displayed categories are represented, not all surgeries. The ten published rows have no missing values; original database collection and missing-category handling are unconfirmed. The tables cannot be linked to identify procedure-specific stay lengths or staff assignments. The SQLite teaching examples use fictional IDs, dates, visits and staff assignments.
