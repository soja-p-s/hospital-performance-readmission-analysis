SELECT * FROM diabetes_patients ;

"standardize missing values"
UPDATE diabetes_patients 
SET diag_1 = 'UnKnown'
WHERE diag_1 IS NULL;

UPDATE diabetes_patients
SET diag_2 = 'UnKnown'
WHERE diag_2 IS NULL OR diag_2 = 'Missing';

UPDATE diabetes_patients
SET diag_3 = 'UnKnown'
WHERE diag_3 IS NULL OR diag_3 = 'Missing';

SELECT MIN(time_in_hospital), MAX(time_in_hospital) FROM diabetes_patients;
SELECT MIN(num_lab_procedures), MAX(num_lab_procedures) FROM diabetes_patients;
SELECT MIN(age_numeric), MAX(age_numeric) FROM  diabetes_patients;

SELECT DISTINCT admission_type FROM diabetes_patients;

SELECT DISTINCT stay_category FROM diabetes_patients;

"Create SQL Views for Analysis"
"Readmission Rate by Admission Type"
CREATE VIEW readmission_summary AS
SELECT admission_type,
       COUNT(*) AS total_admissions,
       SUM(readmission_flag) AS total_readmissions,
       ROUND(SUM(readmission_flag)*100.0/COUNT(*),2) AS readmission_rate
FROM diabetes_patients
GROUP BY admission_type
ORDER BY readmission_rate DESC;

SELECT * FROM readmission_summary;

"Hospital Stay Analysis"
CREATE VIEW stay_summary AS
SELECT stay_category,
       AVG(time_in_hospital) AS avg_stay,
       COUNT(*) AS total_patients
FROM diabetes_patients
GROUP BY stay_category
ORDER BY avg_stay DESC;

SELECT * FROM stay_summary ;

"Age Group vs Readmission"
CREATE VIEW age_readmission AS
SELECT age_group,
       age_numeric,
       COUNT(*) AS total_patients,
       SUM(readmission_flag) AS readmitted,
       ROUND(SUM(readmission_flag)*100.0/COUNT(*),2) AS readmission_rate
FROM diabetes_patients
GROUP BY age_group, age_numeric
ORDER BY age_numeric;

SELECT * FROM age_readmission;

"Patient Type vs Readmission"
CREATE VIEW patient_type_readmission AS
SELECT patient_type,
       COUNT(*) AS total_patients,
       SUM(readmission_flag) AS readmitted,
       ROUND(SUM(readmission_flag)*100.0/COUNT(*),2) AS readmission_rate
FROM diabetes_patients
GROUP BY patient_type;
SELECT * FROM patient_type_readmission;
"Create a KPI Summary Table in SQL"
CREATE TABLE kpi_summary AS
SELECT
    COUNT(*) AS total_admissions,
    ROUND(SUM(readmission_flag)*100.0/COUNT(*),2) AS overall_readmission_rate,
    ROUND(AVG(time_in_hospital),2) AS avg_length_of_stay,
    SUM(CASE WHEN readmission_type = 'Within 30 days' THEN 1 ELSE 0 END) AS high_risk_readmissions
FROM diabetes_patients;
SELECT * FROM kpi_summary ;