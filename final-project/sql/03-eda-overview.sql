-- General Dataset Overview

SELECT
    COUNT(*) AS Total_Encounters,

    COUNT(DISTINCT patient_nbr) AS Unique_Patients,

    SUM(time_in_hospital) AS Total_Hospital_Days,

    CAST(AVG(CAST(time_in_hospital AS FLOAT))
        AS DECIMAL(10,2)) AS Avg_Hospital_Stay,

    CAST(AVG(CAST(num_lab_procedures AS FLOAT))
        AS DECIMAL(10,2)) AS Avg_Lab_Procedures,

    CAST(AVG(CAST(num_procedures AS FLOAT))
        AS DECIMAL(10,2)) AS Avg_Procedures,

    CAST(AVG(CAST(num_medications AS FLOAT))
        AS DECIMAL(10,2)) AS Avg_Medications,

    SUM(number_emergency) AS Total_Emergency_Visits,

    SUM(number_inpatient) AS Total_Previous_Inpatient_Visits,

    SUM(number_outpatient) AS Total_Outpatient_Visits

FROM dbo.diabetic_data_clean;



----------------------------------------------------------------

-- Gender Distribution

SELECT
    gender AS Gender,

    COUNT(*) AS Total_Encounters,

    COUNT(DISTINCT patient_nbr) AS Unique_Patients,

    CAST(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM dbo.diabetic_data_clean)
        AS DECIMAL(10,2)
    ) AS Percentage

FROM dbo.diabetic_data_clean

GROUP BY gender

ORDER BY Total_Encounters DESC;



-- Age Group Distribution

SELECT
    age AS Age_Group,

    COUNT(*) AS Total_Encounters,

    COUNT(DISTINCT patient_nbr) AS Unique_Patients,

    CAST(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM dbo.diabetic_data_clean)
        AS DECIMAL(10,2)
    ) AS Percentage

FROM dbo.diabetic_data_clean

GROUP BY age

ORDER BY
    CASE age
        WHEN '[0-10)' THEN 1
        WHEN '[10-20)' THEN 2
        WHEN '[20-30)' THEN 3
        WHEN '[30-40)' THEN 4
        WHEN '[40-50)' THEN 5
        WHEN '[50-60)' THEN 6
        WHEN '[60-70)' THEN 7
        WHEN '[70-80)' THEN 8
        WHEN '[80-90)' THEN 9
        WHEN '[90-100)' THEN 10
    END;

    -- Race Distribution

SELECT
    race AS Race,

    COUNT(*) AS Total_Encounters,

    COUNT(DISTINCT patient_nbr) AS Unique_Patients,

    CAST(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM dbo.diabetic_data_clean)
        AS DECIMAL(10,2)
    ) AS Percentage

FROM dbo.diabetic_data_clean

GROUP BY race

ORDER BY Total_Encounters DESC;


-------------------------------------------

-- Hospital Stay Distribution

SELECT
    time_in_hospital AS Hospital_Stay_Days,

    COUNT(*) AS Total_Encounters,

    CAST(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM dbo.diabetic_data_clean)
        AS DECIMAL(10,2)
    ) AS Percentage

FROM dbo.diabetic_data_clean

GROUP BY time_in_hospital

ORDER BY time_in_hospital;




-- Medical Activity Overview

SELECT
    SUM(num_lab_procedures) AS Total_Lab_Procedures,

    Round(AVG(CAST(num_lab_procedures AS FLOAT)),2)
        AS Avg_Lab_Procedures,

    SUM(num_procedures) AS Total_Procedures,

    Round(AVG(CAST(num_procedures AS FLOAT)),2)
        AS Avg_Procedures,

    SUM(num_medications) AS Total_Medications,

    Round(AVG(CAST(num_medications AS FLOAT)),2)
        AS Avg_Medications

FROM dbo.diabetic_data_clean;

-- Previous Visits Overview

SELECT
    SUM(number_outpatient) AS Total_Outpatient_Visits,
    SUM(number_emergency) AS Total_Emergency_Visits,
    SUM(number_inpatient) AS Total_Inpatient_Visits,

    Round(AVG(CAST(number_outpatient AS FLOAT)),2)
        AS Avg_Outpatient_Visits,

    Round(AVG(CAST(number_emergency AS FLOAT)),2)
        AS Avg_Emergency_Visits,

    Round(AVG(CAST(number_inpatient AS FLOAT)),2)
        AS Avg_Inpatient_Visits

FROM dbo.diabetic_data_clean;
