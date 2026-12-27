-- SQLite CLI. Use an in-memory database and run from the repository root.
.bail on
.mode csv
CREATE TABLE stays(days INTEGER PRIMARY KEY CHECK(days>0), records INTEGER NOT NULL CHECK(records>=0)) STRICT;
CREATE TABLE surgeries(category TEXT PRIMARY KEY,records INTEGER NOT NULL CHECK(records>0)) STRICT;
.import --skip 1 data/stays.csv stays
.import --skip 1 data/surgeries.csv surgeries
.headers on
-- These are counts per duration. Weight by frequency, including for the median.
WITH cumulative AS (
  SELECT *, SUM(records) OVER (ORDER BY days) AS running,
         SUM(records) OVER () AS n
  FROM stays
)
SELECT SUM(records) AS records, SUM(days*records) AS recorded_days,
       ROUND(1.0*SUM(days*records)/SUM(records),3) AS mean_days,
       (MIN(CASE WHEN running >= (n+1)/2 THEN days END) +
        MIN(CASE WHEN running >= (n+2)/2 THEN days END))/2.0 AS median_days
FROM cumulative;

SELECT category, records, DENSE_RANK() OVER (ORDER BY records DESC) AS frequency_rank
FROM surgeries ORDER BY records DESC, category;

WITH grouped AS (
  SELECT CASE WHEN days<=5 THEN '1–5' WHEN days<=10 THEN '6–10' ELSE '11–45' END AS duration,
         MIN(days) AS start_day, SUM(records) AS records, SUM(records*days) AS recorded_days
  FROM stays GROUP BY duration
)
SELECT duration,records,recorded_days,
       ROUND(100.0*records/SUM(records) OVER (),1) AS record_pct,
       ROUND(100.0*recorded_days/SUM(recorded_days) OVER (),1) AS day_pct
FROM grouped ORDER BY start_day;
