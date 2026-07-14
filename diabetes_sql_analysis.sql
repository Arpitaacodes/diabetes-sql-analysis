-- Diabetes Risk Analysis using SQL
-- Dataset: Pima Indians Diabetes Dataset (768 patient records)
-- Tools: SQLite

-- Query 1: Diabetes rate and clinical averages by age group
SELECT 
    CASE 
        WHEN Age < 30 THEN '20-29'
        WHEN Age < 40 THEN '30-39'
        WHEN Age < 50 THEN '40-49'
        WHEN Age < 60 THEN '50-59'
        ELSE '60+'
    END AS age_group,
    COUNT(*) AS total_patients,
    SUM(Outcome) AS diabetic_count,
    ROUND(100.0 * SUM(Outcome) / COUNT(*), 1) AS diabetes_rate_pct,
    ROUND(AVG(Glucose), 1) AS avg_glucose,
    ROUND(AVG(BMI), 1) AS avg_bmi
FROM patients
GROUP BY age_group
ORDER BY diabetes_rate_pct DESC;

-- Finding: 50-59 age group has highest diabetes rate (59.6%), higher than 60+ group (28.1%)


-- Query 2: Window function - rank diabetic patients by glucose within each age group
WITH age_bucketed AS (
    SELECT *,
        CASE 
            WHEN Age < 30 THEN '20-29'
            WHEN Age < 40 THEN '30-39'
            WHEN Age < 50 THEN '40-49'
            WHEN Age < 60 THEN '50-59'
            ELSE '60+'
        END AS age_group
    FROM patients
)
SELECT 
    age_group,
    Glucose,
    BMI,
    Outcome,
    ROUND(AVG(Glucose) OVER (PARTITION BY age_group), 1) AS group_avg_glucose,
    RANK() OVER (PARTITION BY age_group ORDER BY Glucose DESC) AS glucose_rank_in_group
FROM age_bucketed
WHERE Outcome = 1
ORDER BY age_group, glucose_rank_in_group;


-- Query 3: Subquery - identify high-risk patients (above-average glucose AND BMI)
SELECT COUNT(*) as high_risk_patients
FROM patients
WHERE Glucose > (SELECT AVG(Glucose) FROM patients)
  AND BMI > (SELECT AVG(BMI) FROM patients)
  AND Outcome = 1;

-- Finding: 138 diabetic patients have both above-average glucose and BMI
