# Data-analysis
# LinkedIn Data Jobs Market Analysis (2023–2024)

An end-to-end analysis of data-related job postings on LinkedIn, built as the capstone project of a **Data Analysis Diploma** (SQL, Power Query, Power BI & DAX).

## Project Question

> Which data roles are most in demand, and how do salary, location, seniority and work type differ across those roles?

## Dataset

- **Source:** [LinkedIn Job Postings (2023–2024) on Kaggle](https://www.kaggle.com/datasets/arshkon/linkedin-job-postings)
- **Original size:** 124,000+ job postings
- **After filtering:** 1,310 relevant postings in three role categories
- **Posting dates in the sample:** 5–20 April 2024

| Role_Category | Example titles |
|---|---|
| Data Analytics | Data Analyst, BI Analyst, Business Intelligence Analyst, Reporting Analyst |
| Data Science | Data Scientist, Machine Learning Engineer |
| Data Engineering | Data Engineer, Analytics Engineer, Data Architect |

Unrelated roles (Financial Analyst, Software Engineer, Systems Analyst, etc.) were excluded.

## Tools

`SQLite (DB Browser)` · `SQL` · `Power Query (M)` · `Power BI Desktop` · `DAX`

## Workflow

### 1. SQL – preparation
- Imported `postings.csv` into SQLite and checked row counts and distinct `job_id` values
- Filtered roles with `WHERE` + `LIKE`
- Created `Role_Category` with a `CASE` expression
- Created `Annualized_Salary` from `med_salary`:
  - Hourly × 2,080 · Monthly × 12 · Yearly × 1
  - Missing salary stays `NULL` (never zero)
- Saved the final query as the view `v_data_jobs_clean` and exported it to CSV

### 2. Power Query – cleaning
- Set data types (`job_id`/`company_id` as Text, dates as Date, salary as Decimal)
- Trimmed and cleaned text columns, replaced blank locations with "Unknown"
- Removed blank and duplicate `job_id` values
- Loaded the cleaned table as `FactJobs`

### 3. Data model
- `DimDate` table covering the minimum and maximum posting dates
- One-to-many relationship `DimDate[Date]` → `FactJobs[posting_date]`, marked as the date table

### 4. DAX measures
`Total Job Postings` · `Total Companies` · `Jobs With Salary` · `Salary Coverage %` · `Median Annual Salary` · `Remote Jobs` · `Remote Jobs %` · `Total Applications`

### 5. Report (2 pages)
- **Job Market Overview:** KPI cards, postings by role, top 10 locations, postings over time, slicers
- **Salary & Work Type:** median salary by role, postings by role and seniority, work type distribution, summary table

## Key Findings

| Metric | Value |
|---|---|
| Relevant job postings | **1,310** |
| Role with the most postings | **Data Engineering** (515), then Data Analytics (461), then Data Science (334) |
| Postings that disclose salary | 426 (**≈ 32.5%**) |
| Median annual salary | **≈ 135,000 USD** |
| Remote-allowed postings | 433 (**≈ 33.1%**) |

- **Data Science** has the highest median salary (≈ 166K), followed by Data Engineering (≈ 145K) and Data Analytics (≈ 100K).
- Roughly one third of postings allow remote work.

## Handling Missing Salary

Missing salaries were kept as `NULL`/blank and **never replaced with zero**. They are excluded from the median calculation but still counted in total postings, and the impact is shown through the **Salary Coverage %** measure.

## Limitations

1. **Low salary coverage (≈ 32.5%):** the median reflects only postings that disclose salary and may not represent the whole market.
2. **Short time window:** all postings fall within about two weeks of April 2024, so no long-term trend can be concluded. Some extreme salary values may also exist.

## Recommendations

1. Learners focused on data analysis should build data-engineering skills (advanced SQL, data pipelines), where demand and pay are higher.
2. Job seekers should compare offers against the median by role and prioritise postings that disclose salary.

## Dashboard Preview

![Job Market Overview](images/page1_overview.png)
![Salary and Work Type](images/page2_salary_worktype.png)

## Repository Structure

```
├── README.md
├── sql/        Capstone.sql
├── powerbi/    Capstone.pbix
├── data/       v_data_jobs_clean.csv
├── images/     dashboard screenshots
└── docs/       Project_Summary.pdf
```

## How to Reproduce

1. Download `postings.csv` from Kaggle and import it into SQLite as a table named `postings` (first row = column names).
2. Run `sql/Capstone.sql` to create the view `v_data_jobs_clean`, then export it to CSV.
3. Open `powerbi/Capstone.pbix` in Power BI Desktop and point the data source to your CSV path, then click **Refresh**.

## Author

**[mayer hany]**
[www.linkedin.com/in/mayer-hany-322b1824b] · [mayerhany05@gmail.com]

*Dataset credit: Kaggle user arshkon. This project is for educational purposes.*
