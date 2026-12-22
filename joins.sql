-- Fictional example only. One patient returns for a second admission.
.bail on
.headers on
.mode csv
PRAGMA foreign_keys=ON;
CREATE TABLE nurse(nurse_id INTEGER PRIMARY KEY);
CREATE TABLE bedrecords(admission_id INTEGER PRIMARY KEY,patient_id INTEGER NOT NULL,
  nurse_id INTEGER REFERENCES nurse,admitted TEXT,discharged TEXT);
CREATE TABLE surgeryrecord(surgery_id INTEGER PRIMARY KEY,admission_id INTEGER REFERENCES bedrecords,
  nurse_id INTEGER REFERENCES nurse,category TEXT);
INSERT INTO nurse VALUES (1),(2),(3);
INSERT INTO bedrecords VALUES
 (101,10,1,'2020-01-01','2020-01-04'),
 (102,10,1,'2020-02-01','2020-02-10'),
 (103,11,2,'2020-03-01','2020-03-06'),
 (104,12,2,'2020-04-01',NULL);
INSERT INTO surgeryrecord VALUES (1,101,2,'A'),(2,101,2,'A'),(3,103,1,'B');

-- A repeated category in one admission contributes once to its stay average.
WITH categories AS (SELECT DISTINCT admission_id,category FROM surgeryrecord)
SELECT category,COUNT(*) AS admissions,
       AVG(julianday(discharged)-julianday(admitted)) AS mean_days
FROM categories JOIN bedrecords USING(admission_id)
WHERE discharged>=admitted GROUP BY category ORDER BY category;

-- Reduce both one-to-many relationships before joining to avoid inflated counts.
WITH beds AS (SELECT nurse_id,COUNT(*) AS assignments FROM bedrecords GROUP BY nurse_id),
ops AS (SELECT nurse_id,COUNT(*) AS procedures FROM surgeryrecord GROUP BY nurse_id)
SELECT n.nurse_id,COALESCE(assignments,0) AS assignments,COALESCE(procedures,0) AS procedures
FROM nurse n LEFT JOIN beds USING(nurse_id) LEFT JOIN ops USING(nurse_id)
ORDER BY n.nurse_id;
