-- MySQL 8 adaptation of the original course queries. Read-only.
-- Run only against a schema you are authorized to use. No connection details required here.
SELECT surgery_Type, COUNT(*) AS total_surgeries
FROM surgeryrecord
GROUP BY surgery_Type ORDER BY total_surgeries DESC, surgery_Type LIMIT 10;

WITH lengths AS (
  SELECT TIMESTAMPDIFF(DAY,admission_Date,discharge_Date) AS days_in_bed
  FROM bedrecords WHERE admission_Date IS NOT NULL AND discharge_Date IS NOT NULL
)
SELECT days_in_bed, COUNT(*) AS bed_records,
       ROUND(SUM(days_in_bed*COUNT(*)) OVER ()/SUM(COUNT(*)) OVER (),2) AS overall_mean
FROM lengths GROUP BY days_in_bed ORDER BY days_in_bed;

-- Count assignments and assists independently, then report anonymous frequencies.
WITH beds AS (SELECT nurse_Id,COUNT(admission_Id) AS assignments FROM bedrecords GROUP BY nurse_Id),
ops AS (SELECT nurse_Id,COUNT(surgery_Id) AS assists FROM surgeryrecord GROUP BY nurse_Id)
SELECT COALESCE(assignments,0) AS bed_assignments,COALESCE(assists,0) AS surgeries_assisted,
       COUNT(*) AS nurses
FROM nurse n LEFT JOIN beds USING(nurse_Id) LEFT JOIN ops USING(nurse_Id)
GROUP BY COALESCE(assignments,0),COALESCE(assists,0)
ORDER BY bed_assignments DESC,surgeries_assisted DESC;

-- Audit the risk of ambiguous patient-only links before analyzing procedure stays.
SELECT COUNT(*) AS patients_with_multiple_admissions FROM (
  SELECT patient_Id FROM bedrecords WHERE patient_Id IS NOT NULL
  GROUP BY patient_Id HAVING COUNT(DISTINCT admission_Id)>1
) repeated_admissions;
