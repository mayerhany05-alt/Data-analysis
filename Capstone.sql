-- LinkedIn Job Market Analysis: source table is postings in ../Capstone.db
-- Recreate the reproducible final view. No raw table changes are made.
-- Role matching intentionally uses named title patterns and explicit exclusions.
-- Salaries are USD only; hourly, monthly, and yearly are annualized.

DROP VIEW IF EXISTS v_data_jobs_clean;
CREATE VIEW v_data_jobs_clean AS
WITH classified AS (
 SELECT p.*,
  COALESCE(NULLIF(TRIM(p.company_name),''), c.name) AS joined_company_name,
  COALESCE(NULLIF(TRIM(p.med_salary),''),s.med_salary) AS chosen_med_salary,
  COALESCE(NULLIF(TRIM(p.min_salary),''),s.min_salary) AS chosen_min_salary,
  COALESCE(NULLIF(TRIM(p.max_salary),''),s.max_salary) AS chosen_max_salary,
  COALESCE(NULLIF(TRIM(p.pay_period),''),s.pay_period) AS chosen_pay_period,
  COALESCE(NULLIF(TRIM(p.currency),''),s.currency) AS chosen_currency,
  CASE
   WHEN lower(p.title) LIKE '%data scientist%' OR lower(p.title) LIKE '%machine learning engineer%'
     OR lower(p.title) LIKE '%machine learning scientist%' THEN 'Data Science'
   WHEN lower(p.title) LIKE '%data engineer%' OR lower(p.title) LIKE '%analytics engineer%'
     OR lower(p.title) LIKE '%data architect%' THEN 'Data Engineering'
   WHEN lower(p.title) LIKE '%data analyst%' OR lower(p.title) LIKE '%bi analyst%'
     OR lower(p.title) LIKE '%business intelligence analyst%' OR lower(p.title) LIKE '%reporting analyst%'
     THEN 'Data Analytics'
  END AS Role_Category
 FROM postings p
 LEFT JOIN raw_companies c ON p.company_id=c.company_id
 LEFT JOIN raw_salaries s ON p.job_id=s.job_id
 WHERE p.job_id IS NOT NULL AND trim(coalesce(p.title,'')) <> ''
  AND (lower(p.title) LIKE '%data analyst%' OR lower(p.title) LIKE '%bi analyst%'
    OR lower(p.title) LIKE '%business intelligence analyst%' OR lower(p.title) LIKE '%reporting analyst%'
    OR lower(p.title) LIKE '%data scientist%' OR lower(p.title) LIKE '%machine learning engineer%'
    OR lower(p.title) LIKE '%machine learning scientist%' OR lower(p.title) LIKE '%data engineer%'
    OR lower(p.title) LIKE '%analytics engineer%' OR lower(p.title) LIKE '%data architect%')
  AND lower(p.title) NOT LIKE '%financial%' AND lower(p.title) NOT LIKE '%cyber%'
  AND lower(p.title) NOT LIKE '%software engineer%' AND lower(p.title) NOT LIKE '%software developer%'
  AND lower(p.title) NOT LIKE '%systems analyst%'
), prep AS (
 SELECT *, CASE upper(trim(chosen_pay_period)) WHEN 'HOURLY' THEN 2080.0 WHEN 'MONTHLY' THEN 12.0
   WHEN 'YEARLY' THEN 1.0 END AS factor,
   CASE WHEN upper(chosen_currency)='USD' THEN coalesce(cast(chosen_med_salary AS REAL),
    CASE WHEN cast(chosen_min_salary AS REAL) IS NOT NULL AND cast(chosen_max_salary AS REAL) IS NOT NULL
    THEN (cast(chosen_min_salary AS REAL)+cast(chosen_max_salary AS REAL))/2.0 END) END AS pay_basis
 FROM classified WHERE Role_Category IS NOT NULL
), numbered AS (
 SELECT *, row_number() OVER (PARTITION BY job_id ORDER BY listed_time DESC) AS job_rank
 FROM prep
)
SELECT job_id,company_id,joined_company_name AS company_name,title,Role_Category,location,
 date(listed_time/1000,'unixepoch') AS posting_date,
 CASE WHEN pay_basis IS NOT NULL AND factor IS NOT NULL THEN pay_basis*factor END AS Annualized_Salary,
 formatted_work_type AS Work_Type,work_type,formatted_experience_level AS Seniority,
 formatted_work_type,cast(remote_allowed AS INTEGER) AS remote_allowed,
 views,applies,chosen_currency AS currency,chosen_pay_period AS pay_period,
 chosen_min_salary AS min_salary,chosen_med_salary AS med_salary,chosen_max_salary AS max_salary,listed_time
FROM numbered
WHERE job_rank=1;

-- Validation queries
-- Join keys are one-to-one in the supplied CSVs; unique key checks show that
-- LEFT JOINs cannot fan out a posting. View-level IDs are checked below.
SELECT 'raw_companies' AS source, count(*) AS rows, count(distinct company_id) AS unique_keys,
       sum(company_id IS NULL) AS null_keys FROM raw_companies
UNION ALL
SELECT 'raw_salaries', count(*), count(distinct job_id), sum(job_id IS NULL) FROM raw_salaries;
SELECT count(*) AS rows, count(distinct job_id) AS distinct_jobs,
 sum(job_id IS NULL) AS missing_job_ids FROM v_data_jobs_clean;
SELECT Role_Category,count(*) AS jobs FROM v_data_jobs_clean GROUP BY 1;
SELECT count(*) AS jobs, count(Annualized_Salary) AS comparable_usd_salary_jobs,
 sum(Annualized_Salary IS NULL) AS NULL_annualized_salary FROM v_data_jobs_clean;
SELECT currency,pay_period,count(*) FROM v_data_jobs_clean
 WHERE Annualized_Salary IS NOT NULL GROUP BY 1,2;
