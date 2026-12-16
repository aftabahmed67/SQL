

-- creating custom row of data - '' has the data, :: specifies the column name 
SELECT 
    '6-12-2026' :: DATE,
    '123' :: INTEGER,
    'true' :: BOOLEAN,
    '3.143' :: REAL;

-- retrieving data from table, AS renames columns in output from input. 
SELECT 
    job_title_short AS title,
    job_location AS location,
    job_posted_date :: DATE AS date

FROM
    job_postings_fact

-- job tables 

CREATE TABLE january_jobs AS 
    SELECT *
    FROM job_postings_fact

    WHERE EXTRACT(MONTH FROM job_posted_date) = 1;

CREATE TABLE february_jobs AS 
    SELECT *
    FROM job_postings_fact

    WHERE EXTRACT(MONTH FROM job_posted_date) = 2;

CREATE TABLE march_jobs AS 
    SELECT *
    FROM job_postings_fact

    WHERE EXTRACT(MONTH FROM job_posted_date) = 3;

CREATE TABLE april_jobs AS 
    SELECT *
    FROM job_postings_fact

    WHERE EXTRACT(MONTH FROM job_posted_date) = 4;

CREATE TABLE may_jobs AS 
    SELECT *
    FROM job_postings_fact

    WHERE EXTRACT(MONTH FROM job_posted_date) = 5;

CREATE TABLE june_jobs AS 
    SELECT *
    FROM job_postings_fact

    WHERE EXTRACT(MONTH FROM job_posted_date) = 6;

CREATE TABLE july_jobs AS 
    SELECT *
    FROM job_postings_fact

    WHERE EXTRACT(MONTH FROM job_posted_date) = 7;

CREATE TABLE august_jobs AS 
    SELECT *
    FROM job_postings_fact

    WHERE EXTRACT(MONTH FROM job_posted_date) = 8;

CREATE TABLE september_jobs AS 
    SELECT *
    FROM job_postings_fact

    WHERE EXTRACT(MONTH FROM job_posted_date) = 9;

CREATE TABLE october_jobs AS 
    SELECT *
    FROM job_postings_fact

    WHERE EXTRACT(MONTH FROM job_posted_date) = 10;

CREATE TABLE november_jobs AS 
    SELECT *
    FROM job_postings_fact

    WHERE EXTRACT(MONTH FROM job_posted_date) = 11;

CREATE TABLE december_jobs AS 
    SELECT *
    FROM job_postings_fact

    WHERE EXTRACT(MONTH FROM job_posted_date) = 12;

-- CASE is basically an IF statement - It contains a CASE, WHEN, THEN, ELSE and END.
-- END AS is where the table name is given. THEN is the outcome required when the WHEN is met.  

SELECT
    job_location,
    job_title_short,
    COUNT (job_id) AS number_of_jobs,
    CASE 
        WHEN job_location = 'Anywhere' THEN 'Remote'
        WHEN job_location = 'New York, NY' THEN 'Local'
        ELSE 'Onsite'
    END AS location_category
FROM job_postings_fact
WHERE job_location NOT IN ('New York, NY', 'Anywhere')

GROUP BY location_category,job_location,job_title_short

ORDER BY number_of_jobs DESC;

-- TO_CHAR allows to change text format, in this case, the COUNT changes from 00000 to 00,000 

SELECT
TO_CHAR(COUNT (job_id), 'FM999,999,999') AS number_of_jobs,
CASE 
    WHEN job_title_short IN ('Data Analyst', 'Data Scientist', 'Data Engineer') THEN 'Data Nerd'
    ELSE 'Not Data Nerd'
END AS Classification
FROM job_postings_fact

GROUP BY Classification;


SELECT
    TO_CHAR(COUNT (job_id), 'FM999,999,999') AS number_of_jobs,
    CASE 
        WHEN job_location = 'Anywhere' THEN 'Remote'
        WHEN job_location = 'New York, NY' THEN 'Local'
        ELSE 'Onsite'
    END AS location_category
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst'
GROUP BY location_category;

SELECT
COUNT(job_id) AS job_count,
    CASE
        WHEN salary_year_avg >= 15000 AND salary_year_avg <= 50000 THEN 'Low Salary'
        WHEN salary_year_avg > 50000 AND salary_year_avg <= 150000 THEN 'Standard Salary'
        WHEN salary_year_avg IS NULL THEN 'No Salary Listed'
        ELSE 'High Salary'
    END AS salary_bucket
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst'
GROUP BY salary_bucket
ORDER BY job_count DESC;

-- Sub Queries. Done to conduct calculations, code executions prior to main query. So 1+1(1*1), 1*1 will be done first then multipled with 1+1. 

SELECT *
FROM (
    SELECT *
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date) = 1
) AS january_job


-- CTE otherwise known as Common Table Expression - WITH and then is followed by a SELECT later with a FROM referring
-- table created by the WITH statement. 

WITH march_job AS (
    SELECT * 
    FROM job_postings_fact
    WHERE EXTRACT(MONTH FROM job_posted_date) = 3
)

SELECT *
FROM march_job;

SELECT
    company_id,
    name AS company_name
FROM
    company_dim
WHERE company_id IN (

SELECT
    company_id
FROM
    job_postings_fact
WHERE
    job_no_degree_mention = true

)

WITH company_job_count AS (
    SELECT
        company_id,
        COUNT(job_id) AS num_of_jobs
    FROM
        job_postings_fact


    GROUP BY company_id
)

SELECT
    company_dim.name AS company_name,
    company_job_count.num_of_jobs
FROM
    company_dim
LEFT JOIN company_job_count ON company_job_count.company_id = company_dim.company_id

ORDER BY num_of_jobs DESC;

WITH remote_job_skills AS (
SELECT
    skill_id,
    COUNT (*) as skill_count
FROM
    skills_job_dim AS skills_to_job
INNER JOIN job_postings_fact AS job_postings ON job_postings.job_id = skills_to_job.job_id
WHERE job_work_from_home = TRUE AND job_postings.job_title_short = 'Data Analyst'
GROUP BY skill_id 

)

SELECT
    skills.skill_id,
    skills AS skill_name,
    skill_count
FROM remote_job_skills
INNER JOIN skills_dim AS skills ON remote_job_skills.skill_id = skills.skill_id
ORDER BY skill_count DESC
LIMIT 5;

-- UNION , combines results from 2+ tables using multiple select statements. everything between the tables have to match.
-- UNION removes duplicated rows, UNION ALL keeps all rows. 

WITH jobs_first_quarter AS (
    
    SELECT *
    FROM 
        january_jobs

    UNION ALL

    SELECT *
    FROM
        february_jobs

    UNION ALL

    SELECT *
    FROM
        march_jobs
)

SELECT 
    job_title_short,
    job_location,
    job_via,
    job_posted_date :: DATE,
    salary_year_avg
FROM jobs_first_quarter

WHERE 
    salary_year_avg > 70000 AND
    job_title_short = 'Data Analyst'
ORDER BY salary_year_avg DESC

LIMIT 100;


WITH jobs_first_quarter AS (
    
    SELECT *
    FROM 
        january_jobs

    UNION ALL

    SELECT *
    FROM
        february_jobs

    UNION ALL

    SELECT *
    FROM
        march_jobs
)

SELECT
    job_location,
    COUNT (*) job_place
FROM jobs_first_quarter

WHERE salary_year_avg > 100000
GROUP BY job_location

 