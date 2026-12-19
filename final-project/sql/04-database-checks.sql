-- Select the project database
USE Data_Final_Project;
GO

-- Check the current database
SELECT DB_NAME() AS Current_Database;
GO


-- Check if the diabetic_data table exists
SELECT *
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_NAME = 'diabetic_data';
GO

-- Check the total number of records
SELECT COUNT(*) AS Total_Rows
FROM dbo.diabetic_data;
GO

-- Display the first 10 records
SELECT TOP 10 *
FROM dbo.diabetic_data;
GO

-- Inspect table structure and data types
EXEC sp_help 'dbo.diabetic_data';
GO