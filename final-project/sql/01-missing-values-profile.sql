-- Missing Values Analysis for all columns

DECLARE @SQL NVARCHAR(MAX);

-- Generate a query for every column
SELECT @SQL = STUFF((
    SELECT
        ' UNION ALL SELECT ' +
        '''' + name + ''' AS Column_Name, ' +
        'COUNT(*) AS Total_Rows, ' +
        'SUM(CASE WHEN ' +
        'TRY_CONVERT(NVARCHAR(4000), ' + QUOTENAME(name) + ') IS NULL ' +
        'OR LTRIM(RTRIM(TRY_CONVERT(NVARCHAR(4000), ' +
        QUOTENAME(name) + '))) IN ('''', ''?'') ' +
        'THEN 1 ELSE 0 END) AS Missing_Count ' +
        'FROM dbo.diabetic_data_raw'
    FROM sys.columns
    WHERE object_id = OBJECT_ID('dbo.diabetic_data_raw')
    FOR XML PATH(''), TYPE
).value('.', 'NVARCHAR(MAX)'), 1, 11, '');

-- Calculate missing percentage
SET @SQL = '
SELECT
    Column_Name,
    Total_Rows,
    Missing_Count,
    CAST(
        Missing_Count * 100.0 / Total_Rows
        AS DECIMAL(6,2)
    ) AS Missing_Percentage
FROM (' + @SQL + ') AS MissingData
ORDER BY Missing_Count DESC;
';

EXEC sp_executesql @SQL;
GO



-- Check duplicate encounter IDs

SELECT
    COUNT(*) AS Total_Rows,
    COUNT(DISTINCT encounter_id) AS Unique_Encounters,
    COUNT(*) - COUNT(DISTINCT encounter_id) AS Duplicate_Count
FROM dbo.diabetic_data_raw;

-- Check exact duplicate records

SELECT COUNT(*) AS Duplicate_Rows
FROM (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY
                encounter_id,
                patient_nbr,
                race,
                gender,
                age,
                weight,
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
                diag_1,
                diag_2,
                diag_3,
                number_diagnoses,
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
                examide,
                citoglipton,
                insulin,
                glyburide_metformin,
                glipizide_metformin,
                glimepiride_pioglitazone,
                metformin_rosiglitazone,
                metformin_pioglitazone,
                change,
                diabetesMed,
                readmitted
            ORDER BY encounter_id
        ) AS Row_Num
    FROM dbo.diabetic_data_raw
) AS DuplicateCheck
WHERE Row_Num > 1;

-- Check patients with multiple hospital encounters

SELECT
    COUNT(*) AS Total_Patients,
    SUM(CASE WHEN Encounter_Count > 1 THEN 1 ELSE 0 END)
        AS Patients_With_Multiple_Encounters
FROM (
    SELECT
        patient_nbr,
        COUNT(*) AS Encounter_Count
    FROM dbo.diabetic_data_raw
    GROUP BY patient_nbr
) AS PatientVisits;


-- Check distinct values in important categorical columns

SELECT 'gender' AS Column_Name, gender AS Value, COUNT(*) AS Total
FROM dbo.diabetic_data_raw
GROUP BY gender

UNION ALL

SELECT 'race', race, COUNT(*)
FROM dbo.diabetic_data_raw
GROUP BY race

UNION ALL

SELECT 'age', age, COUNT(*)
FROM dbo.diabetic_data_raw
GROUP BY age

UNION ALL

SELECT 'readmitted', readmitted, COUNT(*)
FROM dbo.diabetic_data_raw
GROUP BY readmitted

UNION ALL

SELECT 'diabetesMed', diabetesMed, COUNT(*)
FROM dbo.diabetic_data_raw
GROUP BY diabetesMed

ORDER BY Column_Name, Value;

-- Check distinct values in medication columns

SELECT
    'examide' AS Column_Name,
    examide AS Value,
    COUNT(*) AS Total
FROM dbo.diabetic_data_raw
GROUP BY examide

UNION ALL

SELECT
    'citoglipton',
    citoglipton,
    COUNT(*)
FROM dbo.diabetic_data_raw
GROUP BY citoglipton;

-- Check minimum and maximum values in numerical columns

SELECT
    MIN(time_in_hospital) AS Min_Hospital_Days,
    MAX(time_in_hospital) AS Max_Hospital_Days,

    MIN(num_lab_procedures) AS Min_Lab_Procedures,
    MAX(num_lab_procedures) AS Max_Lab_Procedures,

    MIN(num_procedures) AS Min_Procedures,
    MAX(num_procedures) AS Max_Procedures,

    MIN(num_medications) AS Min_Medications,
    MAX(num_medications) AS Max_Medications,

    MIN(number_outpatient) AS Min_Outpatient,
    MAX(number_outpatient) AS Max_Outpatient,

    MIN(number_emergency) AS Min_Emergency,
    MAX(number_emergency) AS Max_Emergency,

    MIN(number_inpatient) AS Min_Inpatient,
    MAX(number_inpatient) AS Max_Inpatient,

    MIN(number_diagnoses) AS Min_Diagnoses,
    MAX(number_diagnoses) AS Max_Diagnoses

FROM dbo.diabetic_data_raw;

-- Check distinct values in important categorical columns

SELECT DISTINCT gender
FROM dbo.diabetic_data_raw;

SELECT DISTINCT age
FROM dbo.diabetic_data_raw;

SELECT DISTINCT readmitted
FROM dbo.diabetic_data_raw;

SELECT DISTINCT race
FROM dbo.diabetic_data_raw;

SELECT DISTINCT change
FROM dbo.diabetic_data_raw;

SELECT DISTINCT diabetesMed
FROM dbo.diabetic_data_raw;


-- Check distinct values in diagnosis columns

SELECT TOP 20 diag_1, COUNT(*) AS Total
FROM dbo.diabetic_data_raw
GROUP BY diag_1
ORDER BY Total DESC;

SELECT TOP 20 diag_2, COUNT(*) AS Total
FROM dbo.diabetic_data_raw
GROUP BY diag_2
ORDER BY Total DESC;

SELECT TOP 20 diag_3, COUNT(*) AS Total
FROM dbo.diabetic_data_raw
GROUP BY diag_3
ORDER BY Total DESC;