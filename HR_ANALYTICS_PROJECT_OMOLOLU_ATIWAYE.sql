SELECT*
FROM M4ace_project.dbo.[HR Data]


-- CLEANING THE DATASET TABLE

SELECT 
    id,
    TRIM(first_name) AS FirstName,
    TRIM(last_name) AS LastName,
    LOWER(TRIM(Gender)) AS Gender,
    birthdate
    race,
    department,
    jobtitle,
    hire_date,
   termdate,
    location,
    location_city,
    location_state,
    CASE 
        WHEN termdate IS NULL THEN 'Active'
        ELSE 'Exited'
    END AS EmploymentStatus
FROM M4ace_project.dbo.[HR Data];


--REMOVE DUPLICATES

DELETE FROM M4ace_project.dbo.[HR Data]
WHERE id NOT IN (
    SELECT MIN(id)
    FROM M4ace_project.dbo.[HR Data]
    GROUP BY first_name, last_name, hire_date
);

-- DEPARTMENT COUNT

SELECT 
    department,
    COUNT(jobtitle) AS Count_jobtitle
FROM M4ace_project.dbo.[HR Data]
GROUP BY Department
ORDER BY Count_jobtitle DESC;

--CREATE A AGE COLUMN
ALTER TABLE M4ace_project.dbo.[HR Data]
ADD  employee_age INT;


UPDATE M4ace_project.dbo.[HR Data]
SET employee_age = DATEDIFF(YEAR,birthdate,GETDATE());


SELECT*
FROM M4ace_project.dbo.[HR Data]

SELECT MIN(employee_age) as MIN_EMPLOYEE_AGE, MAX(employee_age) AS MAX_EMPLOYEE_AGE
FROM M4ace_project.dbo.[HR Data]

-- 1. WHAT IS THE GENDER BREAKDOWN OF EMPLOYEE IN THE COMPANY
SELECT gender, COUNT(*) AS COUNT_gender
FROM M4ace_project.dbo.[HR Data]
WHERE termdate is NULL
GROUP BY GENDER;

--2. WHAT IS THE RACE BREAKDOWN OF THE EMPLOYEE IN THE COMPANY
SELECT race, COUNT(*) AS COUNT
FROM M4ace_project.dbo.[HR Data]
WHERE termdate is NULL
GROUP BY race;

--3. WHAT IS THE AGE DISTRIBUTION OF THE EMPLOYEE IN THE COMPANY
SELECT
    CASE
        WHEN employee_age>=18 AND employee_age<=24 THEN '18-24'
        WHEN employee_age>=25 AND employee_age<=34 THEN '25-34'
        WHEN employee_age>=35 AND employee_age<=44 THEN '35-44'
        WHEN employee_age>=45 AND employee_age<=54 THEN '45-54'
        WHEN employee_age>=55 AND employee_age<=64 THEN '55-64'
        ELSE '65+'
END AS Age_group,
COUNT(*) AS COUNT
FROM M4ace_project.dbo.[HR Data]
WHERE termdate is NULL
GROUP BY
  CASE
        WHEN employee_age>=18 AND employee_age<=24 THEN '18-24'
        WHEN employee_age>=25 AND employee_age<=34 THEN '25-34'
        WHEN employee_age>=35 AND employee_age<=44 THEN '35-44'
        WHEN employee_age>=45 AND employee_age<=54 THEN '45-54'
        WHEN employee_age>=55 AND employee_age<=64 THEN '55-64'
        ELSE '65+'
END
ORDER BY Age_group;

--4.HOW MANY EMPLOYEE WORK AT H.QUATER VS REMOTE
SELECT location, COUNT(*) AS COUNT
FROM M4ace_Project.DBO.[HR Data]
WHERE termdate is NULL
GROUP BY location;

--5. WHAT IS THE AVERAGE LENGHT OF EMPLOYEMENT WHO HAVE BEEN TERMINATED

SELECT CAST(hire_date AS DATE) 
FROM M4ace_Project.dbo.[HR Data];

SELECT CAST(termdate AS DATE) 
FROM M4ace_Project.dbo.[HR Data];

SELECT hire_date
FROM M4ace_Project.dbo.[HR Data]
WHERE TRY_CAST(hire_date AS DATE) IS NULL
  AND hire_date IS NOT NULL;

  SELECT termdate
FROM M4ace_Project.dbo.[HR Data]
WHERE TRY_CAST(termdate AS DATE) IS NULL
  AND termdate IS NOT NULL;

  SELECT 
    CONVERT(DATE, hire_date, 103)
FROM M4ace_Project.dbo.[HR Data];

SELECT Year(termdate) - Year(hire_date) As Lenght_of_emp
FROM M4ace_Project.dbo.[HR Data]
WHERE TRY_CAST(termdate AS DATE) IS NOT NULL AND termdate <= GETDATE();

--6. HOW DOES GENDER DISTRIBUTION VARRY ACCROSS DEPARTMENT AND JOB TITLES
select* 
from m4ace_project.dbo.[HR Data]

SELECT 
gender,jobtitle,department,count(*) as Gender_Distribution
FROM M4ace_project.dbo.[HR Data]
WHERE termdate is NOT NULL
GROUP BY gender,jobtitle,department

SELECT 
gender,department,count(*) as Gender_Distribution
FROM M4ace_project.dbo.[HR Data]
WHERE termdate is NOT NULL
GROUP BY gender,department

--7. WHAT IS THE DISTRIBUTION OF JOBTITLE ACCROSS THE COMPANY
SELECT jobtitle, COUNT(*) AS  COUNT_JOBTITLES
FROM M4ace_project.dbo.[HR Data]
WHERE termdate IS NULL
GROUP BY jobtitle

--8.WHICH DEPARTMENT HAS THE HIGHER TURNOVER/TERMINATION RATE

SELECT 
    department,
    COUNT(*) AS total_count,

    SUM(
        CASE 
            WHEN TRY_CONVERT(DATE, termdate) IS NOT NULL
                 AND TRY_CONVERT(DATE, termdate) <= GETDATE()
            THEN 1 
            ELSE 0 
        END
    ) AS terminated_count,

    ROUND(
        SUM(
            CASE 
                WHEN TRY_CONVERT(DATE, termdate) IS NOT NULL
                     AND TRY_CONVERT(DATE, termdate) <= GETDATE()
                THEN 1 
                ELSE 0 
            END
        ) * 100.0 / COUNT(*), 
    2
    ) AS termination_rate

FROM M4ace_project.dbo.[HR Data]

GROUP BY department

ORDER BY termination_rate;

--9. WHAT IS THE DISTRIBUTION OF EMPLOYEE ACCROSS LOCATION_STATE
SELECT location_state, COUNT(*) AS COUNT
FROM M4ace_Project.dbo.[HR Data]
WHERE termdate IS NULL
GROUP BY location_state

SELECT location_city, COUNT(*) AS COUNT
FROM M4ace_Project.dbo.[HR Data]
WHERE termdate IS NULL
GROUP BY location_city

--10. HOW AS TEH COMPANY EMPLOYEE COUNT CHANGED OVER THE TIME BASED ON HIRE AND TERMINATION DATE

SELECT 
    YEAR(hire_date) AS year,
    
    COUNT(*) AS hires,

    SUM(
        CASE 
            WHEN TRY_CONVERT(DATE, termdate) IS NOT NULL 
                 AND TRY_CONVERT(DATE, termdate) <= GETDATE()
            THEN 1 
            ELSE 0 
        END
    ) AS terminations,

    COUNT(*) - 
    SUM(
        CASE 
            WHEN TRY_CONVERT(DATE, termdate) IS NOT NULL 
                 AND TRY_CONVERT(DATE, termdate) <= GETDATE()
            THEN 1 
            ELSE 0 
        END
    ) AS net_change,

    ROUND(
        SUM(
            CASE 
                WHEN TRY_CONVERT(DATE, termdate) IS NOT NULL 
                     AND TRY_CONVERT(DATE, termdate) <= GETDATE()
                THEN 1 
                ELSE 0 
            END
        ) * 100.0 / COUNT(*), 
    2
    ) AS change_percent

FROM M4ace_Project.dbo.[HR Data]

GROUP BY YEAR(hire_date)

ORDER BY year;

--11. WHAT IS THE TENOR DISTRIBUTION OF EACH DEPARTMENT

SELECT 
    department,

    CASE 
        WHEN tenure_years <= 3 THEN '0-3 years'
        WHEN tenure_years <= 6 THEN '4-6 years'
        WHEN tenure_years <= 8 THEN '6-8 years'
        ELSE '8+ years'
    END AS tenure_group,

    COUNT(*) AS employee_count

FROM (
    SELECT 
        department,

        DATEDIFF(
            YEAR, 
            hire_date, 
            ISNULL(TRY_CONVERT(DATE, termdate), GETDATE())
        ) AS tenure_years

    FROM M4ace_Project.dbo.[HR Data]
) AS subquery

GROUP BY 
    department,
    CASE 
        WHEN tenure_years <= 3 THEN '0-3 years'
        WHEN tenure_years <= 6 THEN '4-6 years'
        WHEN tenure_years <= 8 THEN '6-8 years'
        ELSE '8+ years'
    END

ORDER BY 
    department,
    tenure_group;