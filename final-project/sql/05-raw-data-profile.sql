USE Data_Final_Project;
GO

-- 1. Check total number of records
SELECT COUNT(*) AS Total_Rows
FROM dbo.diabetic_data_raw;


-- 2. Check total number of columns
SELECT COUNT(*) AS Total_Columns
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'diabetic_data_raw';


-- 3. Check data types
EXEC sp_help 'dbo.diabetic_data_raw';


-- Check emergency visits distribution
SELECT
    number_emergency,
    COUNT(*) AS Total_Records
FROM dbo.diabetic_data_raw
GROUP BY number_emergency
ORDER BY number_emergency;


-- Check diabetes medication values
SELECT
    diabetesMed,
    COUNT(*) AS Total_Records
FROM dbo.diabetic_data_raw
GROUP BY diabetesMed;


-- Review column names and data types

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'diabetic_data_raw'
ORDER BY ORDINAL_POSITION;