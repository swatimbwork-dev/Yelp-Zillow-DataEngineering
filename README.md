# Yelp and Zillow Data Engineering Project

**Team Members:**
Swati Mishra Bhatnagar, Jackie Castro

## Project Overview

This project demonstrates an end-to-end data engineering solution built using **Microsoft Fabric**. It integrates Yelp business and customer engagement data with Zillow home-value data to create an analytics-ready dataset.

The project follows the **Medallion Architecture (Bronze, Silver, and Gold)** to ingest, clean, transform, and prepare data for analysis.

The goal is to bring together two different data sources:

- **Yelp:** Business information, customer reviews, user activity, tips, and check-ins.
- **Zillow:** Historical home-value information by ZIP code.

By combining business activity and geographic housing information, the project provides a foundation for exploring relationships between local businesses and residential property values.

## Technology Stack

- Microsoft Fabric
- Fabric Lakehouse
- PySpark
- Delta Lake
- Fabric Data Pipelines
- SQL Analytics Endpoint
- Power BI

## Solution Architecture

The project uses the Medallion Architecture.

### Bronze Layer – Raw Data Ingestion

The Bronze layer stores the ingested source data with minimal transformation.

**Yelp datasets:**
- Business
- Review
- User
- Tip
- Check-in

**Zillow dataset:**
- Historical monthly home-value data

### Silver Layer – Data Cleaning and Transformation

The Silver layer prepares the raw data for analysis.

Key transformations include:
- Data validation and cleaning.
- Duplicate detection and removal.
- ZIP-code standardization.
- Data-type conversion.
- Restructuring Zillow's monthly columns from wide to long format.
- Expanding Yelp check-in timestamps into individual records.
- Filtering invalid records.

### Gold Layer – Analytics-Ready Data

The Gold layer contains curated datasets designed for analytical use.

**Yelp Gold tables:**

| Table | Description |
|---|---|
| `gold_yelp_business_metrics` | Business-level metrics combining business information with review and check-in metrics |
| `gold_yelp_review_trends` | Monthly review trends |
| `gold_yelp_checkin_metrics` | Business-level check-in metrics |
| `gold_yelp_user_metrics` | User-level review and tip engagement metrics |
| `gold_yelp_business_geography` | Geographic business metrics by state, city, and postal code |

**Zillow Gold table:**

| Table | Description |
|---|---|
| `gold_zillow` | Latest available home value for each ZIP code |

### Integrated Gold Dataset

The Yelp and Zillow Gold datasets are integrated using standardized geographic ZIP codes.

The integration uses a full outer join to preserve records from both sources, including ZIP codes that appear in only one dataset.

The resulting table is:

`gold_yelp_zillow_combined`

It includes:
- Yelp business metrics.
- Zillow home-value information.
- Geographic identifiers.
- Match-status information indicating whether a ZIP code was matched, found only in Yelp, or found only in Zillow.

## Data Integration Results

The integration produced the following results:

| Metric | Records |
|---|---:|
| Yelp geographic records before integration | 5,265 |
| Yelp ZIP-level records after aggregation | 1,232 |
| Zillow Gold records | 26,265 |
| Combined Gold records | 26,636 |
| Matched records | 861 |
| Yelp-only records | 371 |
| Zillow-only records | 25,404 |

The full outer join ensures that unmatched ZIP codes are retained rather than discarded.

## Pipeline Orchestration

The project uses Microsoft Fabric Data Pipelines to orchestrate the workflows.

The master pipeline, `Yelp_Zillow_Master_Pipeline`, coordinates:

1. `Run_Yelp_Pipeline`
2. `Run_Zillow_Pipeline`
3. `Run_Yelp_Zillow_Integration_Notebook`

The integration notebook runs after both source pipelines complete successfully.

This provides a coordinated workflow for refreshing the individual datasets and producing the integrated Gold table.

## SQL Analytics Endpoint

The Gold Delta tables are accessible through the Microsoft Fabric Lakehouse **SQL Analytics Endpoint**. This provides a SQL-based way to query the curated data without changing the underlying Lakehouse tables.

The repository's `sql/` folder is intended to contain SQL queries used to inspect or analyze the Gold tables. For example, add queries for:
- Previewing the integrated Yelp-Zillow dataset.
- Summarizing records by match status.
- Checking ZIP-code uniqueness.
- Comparing Yelp business metrics with Zillow home values.

**Important:** The SQL Analytics Endpoint itself is a Fabric workspace resource, not a text file that can be copied into GitHub. Save the SQL statements you used as `.sql` files, and optionally include screenshots of the endpoint and query results.

## Power BI Dashboard

The project includes a Power BI report built using the curated data. The report contains the following pages:

- **Business Metrics** – business-level measures and comparisons.
- **Check-in Metrics** – check-in activity analysis.
- **Review Trends** – review activity over time.
- **Combined** – integrated Yelp and Zillow analysis.

Dashboard screenshots can be added to `images/dashboard/`. Use descriptive filenames so readers can identify each report page.

## Repository Structure

The following is the recommended GitHub repository organization. Create the folders and add the corresponding files as you export or capture them from Microsoft Fabric and Power BI.

```text
Yelp-Zillow-Data-Engineering/
│
├── notebooks/
|   ├── notebooks/bronze
│       ├── Yelp_Bronze_Notebook.ipynb
|   ├── notebooks/silver
│       ├── Yelp_Silver_Notebook.ipynb
│    ├── notebooks/gold
|       ├── Yelp_Gold_Notebook.ipynb
|       
│   └── Yelp_Zillow_Integration_Notebook.ipynb
│
├── sql/
│   ├── Yelp_Zillow_Validation_Query.sql
│   
│
├── images/
│   ├── architecture/
│   │   └── medallion_architecture.png
│   │
│   ├── pipelines/
│   │   └── yelp_zillow_master_pipeline.png
│   │   └── yelp_pipeline.png
│   │   └── zillow_pipeline.png
│   │
│   └── dashboard/
│       ├── business_metrics.png
│       ├── checkin_metrics.png
│       ├── review_trends.png
│       └── combined_dashboard.png
│
├── documentation/
│   ├── milestone_4_transformation.pdf
│   └── project_blog_or_report.pdf
│
├── README.md
└── .gitignore
```

*The names above are suggested filenames. Change them to match the actual exported notebook and document names in your repository. Only include files that you have actually added.*

### Suggested SQL files

Use `sql/yelp_zillow_sql_endpoint_queries.sql` for the SQL statements you ran against the Lakehouse SQL Analytics Endpoint. You can organize the file with comments and headings, for example:

```sql
-- 1. Preview integrated Gold data
SELECT TOP 100 *
FROM dbo.gold_yelp_zillow_combined;

-- 2. Count records by match status
SELECT
    match_status,
    COUNT(*) AS record_count
FROM dbo.gold_yelp_zillow_combined
GROUP BY match_status
ORDER BY record_count DESC;

-- 3. Check for duplicate state-ZIP combinations
SELECT
    state,
    zip_code,
    COUNT(*) AS record_count
FROM dbo.gold_yelp_zillow_combined
GROUP BY state, zip_code
HAVING COUNT(*) > 1;
```

*Check the actual column names in your combined Gold table before using these example queries. If your table uses a different match-status or ZIP-code column name, update the SQL accordingly.*

## Data Quality and Validation

Data-quality checks were performed throughout the transformation process.

Examples include:
- Validation of Yelp business ratings and geographical coordinates.
- Review rating and date validation.
- Duplicate tip detection and removal.
- Check-in timestamp validation.
- ZIP-code format validation.
- Zillow home-value and date validation.
- Duplicate ZIP-month detection.
- Record-count reconciliation across layers.
- Duplicate state-ZIP checks after integration.

The integration output contains 26,636 records with no duplicate state-ZIP combinations.

## Important Data Limitation

The original Yelp review dataset is approximately 5.2 GB. Due to processing constraints, the project processes the first 500,000 review records rather than the complete review dataset.

Therefore, review-based metrics and trends are derived from this processed subset. Geographic business counts and business profile review counts are derived from the original Yelp business dataset.

## Project Outcomes

This project demonstrates practical data engineering concepts, including:

- Medallion architecture implementation.
- Data ingestion from multiple source systems.
- Distributed data transformation using PySpark.
- Delta Lake table creation and management.
- Data-quality validation.
- Data aggregation and modeling.
- Cross-source data integration.
- Pipeline orchestration in Microsoft Fabric.
- SQL-based querying through the Lakehouse SQL Analytics Endpoint.
- Power BI reporting using analytics-ready datasets.

## Acknowledgements

This project was developed as part of **DATA 707 – Data Engineering**.

The project uses publicly available Yelp and Zillow datasets for educational and analytical purposes.
