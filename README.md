# Hospital operations in SQL and R

## Run and verify the public analysis

Install R 4.5.3 and [Quarto](https://quarto.org) plus the SQLite 3.37+ command-line tool. Download and unpack the repository, open a terminal in its root and run:

```sh
Rscript --vanilla run_all.R
```

The first run needs internet access for missing R packages. Source builds may require compilers and system libraries (see the [Linux setup](.github/workflows/reproduce.yml)). The script checks versions against [renv.lock](renv.lock), restores missing or mismatched packages to a separate user cache, and checks the published estimates. It writes HTML reports, charts and session information into a fresh `run-*` directory. Keep that folder together to view the reports and exclude it from commits.

[GitHub Actions](https://github.com/BrendanPeeryAnalytics/hospital-management-sql/actions/workflows/reproduce.yml) runs the same command on pushes and pull requests. This check covers the public inputs below. Optional private inputs and live data collection are outside the check.

## Reproduce the full workflow

[Runnable SQL and R report](reports/demo-study.qmd) · [Temporary SQLite setup](scripts/demo-database.R) · [Original MySQL report](reports/database-study.qmd) · [Original R query script](scripts/Hospital-Data.R)

Install the SQLite command line client, Quarto and the R packages dplyr, knitr and ggplot2. From the repository root run:

    quarto render reports/demo-study.qmd --to html

The example rebuilds the stay histogram and top ten surgery counts from aggregate tables. Patient IDs, dates, links between procedures and stays, and nurse assignments are invented. Use these examples to study joins and plotting only. The real nurse rankings and procedure-specific durations cannot be recovered from the public summaries.

For the private MySQL path only, install DBI and RMariaDB and provide HOSPITAL_HOST, HOSPITAL_DATABASE, HOSPITAL_USER and HOSPITAL_PASSWORD through your local environment. Never commit connection details or private outputs. The two original workflows have been adapted to remove connection literals and names. The historical patient-only join is shown for auditing. It can misattribute repeat visits. The original database was unavailable for testing.

## Project overview

**Brendan Peery** · MySQL · SQLite · R · Quarto

**How much of the recorded time came from longer stays?** Just 77 of 1,000 bed records lasted more than ten days. Together they accounted for 1,645 of 5,128 recorded days. The distinction matters when comparing the number of stays with the time they represent.

![Stays of 11 to 45 days account for 7.7% of records and 32.1% of recorded days.](figures/stays.png)

## What the queries found

| Stay length | Bed records | Recorded days | Share of days |
| --- | ---: | ---: | ---: |
| 1–5 days | 776 | 2,283 | 44.5% |
| 6–10 days | 147 | 1,200 | 23.4% |
| 11–45 days | 77 | 1,645 | 32.1% |

The most common duration was **three days** (244 records). The median was also three days. To recover the mean from the frequency table, multiply each duration by its count, add those products and divide by 1,000. That yields 5.128 days, matching the original report's 5.13 after rounding.

In a separate query, emergency surgery led the ten displayed categories with 39 records, followed by maxillofacial surgery (35) and thoracic surgery (33). Only the ten displayed counts were available. They cannot establish the share of all surgeries.

## A join that changes the answer

The original project linked procedures to stays by patient ID. A patient who returns can have several admissions. In the [fictional SQL example](scripts/joins.sql), one patient has a procedure during a three-day stay and returns for nine days. Joining on patient alone would attach both stays to that procedure. An admission key keeps the answer at three days.

The example also counts bed assignments and surgical assists separately before joining them to the nurse table. This prevents two assignments and two assists from producing four rows per nurse. The left joins retain nurses with zero assignments. Assignment counts alone cannot measure performance.

## Reproduce the project

From the repository root, run each SQLite script in a fresh in-memory database using SQLite CLI 3.37 or newer.

```sh
sqlite3 :memory: < scripts/analysis.sql
sqlite3 :memory: < scripts/joins.sql
Rscript --vanilla scripts/analysis.R
```

- [analysis.sql](scripts/analysis.sql) computes a weighted mean and median, ranks procedures and compares shares with window functions.
- [joins.sql](scripts/joins.sql) builds a small fictional database and demonstrates admission-level joins. The example admission key is an explicit design assumption.
- [analysis.R](scripts/analysis.R) independently checks the results and regenerates the figure. Base R is sufficient, with optional ragg for rendering.
- [report.qmd](reports/report.qmd) renders an HTML report using Quarto and knitr.
- [mysql.sql](scripts/mysql.sql) adapts the original queries for MySQL 8. It requires the original schema and was not run against the source database in this rebuild.

## Repository layout

- `data/`: published aggregate inputs and [data dictionary](data/README.md).
- `scripts/`: R and SQL analysis, fictional SQLite demonstration and historical MySQL queries.
- `reports/`: public Quarto reports and optional local-only MySQL report.
- `figures/`: published chart.
- `run_all.R`: reproducibility runner; `renv.lock`: pinned package versions.

## Data provenance and limits

[stays.csv](data/stays.csv) and [surgeries.csv](data/surgeries.csv) are aggregate counts transcribed from figures in my saved course report. The original database was unavailable for a fresh query, and its underlying data source could not be confirmed. These results describe the course dataset only. One bed record may not equal one unique patient. The original query counted whole days between recorded admission and discharge and excluded missing dates. No census of available beds or observation period was available to estimate occupancy.

This public edition contains no original patient or staff records, connection details or credentials. The original MySQL and R coursework is by Brendan Peery. The aggregate reconstruction, SQLite examples, data checks, visualization and documentation are AI-assisted portfolio additions.
