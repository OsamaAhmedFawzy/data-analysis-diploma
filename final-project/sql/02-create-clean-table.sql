-- Create Clean Dataset
-- Keep the original raw table unchanged

SELECT
    encounter_id,
    patient_nbr,

    CASE WHEN race = '?' THEN 'Unknown'
         ELSE race END AS race,

    gender,
    age,

    admission_type_id,
    discharge_disposition_id,
    admission_source_id,

    time_in_hospital,
    payer_code,
    medical_specialty,

    num_lab_procedures,
    num_procedures,
    num_medications,

    number_outpatient,
    number_emergency,
    number_inpatient,
    number_diagnoses,

    CASE WHEN diag_1 = '?' THEN 'Unknown'
         ELSE diag_1 END AS diag_1,

    CASE WHEN diag_2 = '?' THEN 'Unknown'
         ELSE diag_2 END AS diag_2,

    CASE WHEN diag_3 = '?' THEN 'Unknown'
         ELSE diag_3 END AS diag_3,

    max_glu_serum,
    A1Cresult,

    metformin,
    repaglinide,
    nateglinide,
    chlorpropamide,
    glimepiride,
    acetohexamide,
    glipizide,
    glyburide,
    tolbutamide,
    pioglitazone,
    rosiglitazone,
    acarbose,
    miglitol,
    troglitazone,
    tolazamide,

    insulin,
    glyburide_metformin,
    glipizide_metformin,
    glimepiride_pioglitazone,
    metformin_rosiglitazone,
    metformin_pioglitazone,

    [change],
    diabetesMed,
    readmitted

INTO dbo.diabetic_data_clean

FROM dbo.diabetic_data_raw;


-- 1. Compare Raw and Clean row counts

SELECT
    (SELECT COUNT(*) FROM dbo.diabetic_data_raw) AS Raw_Rows,
    (SELECT COUNT(*) FROM dbo.diabetic_data_clean) AS Clean_Rows;


-- 2. Check Clean table columns

SELECT
    COUNT(*) AS Total_Columns
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'diabetic_data_clean';


-- 3. Check remaining missing values in important columns

SELECT
    SUM(CASE WHEN race = 'Unknown' THEN 1 ELSE 0 END) AS Unknown_Race,
    SUM(CASE WHEN diag_1 = 'Unknown' THEN 1 ELSE 0 END) AS Unknown_Diag1,
    SUM(CASE WHEN diag_2 = 'Unknown' THEN 1 ELSE 0 END) AS Unknown_Diag2,
    SUM(CASE WHEN diag_3 = 'Unknown' THEN 1 ELSE 0 END) AS Unknown_Diag3
FROM dbo.diabetic_data_clean;


-- 4. Check duplicate encounters

SELECT
    COUNT(*) - COUNT(DISTINCT encounter_id) AS Duplicate_Encounters
FROM dbo.diabetic_data_clean;

-- Verify row count and column count

SELECT
    COUNT(*) AS Total_Rows
FROM dbo.diabetic_data_clean;

SELECT
    COUNT(*) AS Total_Columns
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'diabetic_data_clean';


