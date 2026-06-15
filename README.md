\# CAC Master Pipeline — Azure End-to-End



\## Business Problem

When a customer buys a subsidised handset on a 24-month contract, the company 

pays the difference between the full retail price and what the customer pays 

upfront. This pipeline calculates that subsidy on each contract, validates the 

data, flags exceptions, and produces a clean output for financial reporting.



\## Architecture

CSV Files (Raw Data)



↓



Azure Data Lake Storage Gen2 (raw container)



↓



Azure Data Factory (orchestration pipeline)



↓



Azure SQL Database (CAC Master transformation)



↓



Azure Data Lake Storage Gen2 (processed container)



↓



Power BI Dashboard



\## Tech Stack

\- \*\*Azure Data Lake Storage Gen2\*\* — raw and processed file storage

\- \*\*Azure Data Factory\*\* — pipeline orchestration

\- \*\*Azure SQL Database\*\* — data transformation and storage

\- \*\*Power BI\*\* — dashboard and visualisation



\## Pipeline Steps

1\. `sp\_truncate\_staging` — clears staging tables before each run

2\. Copy Activities (x4) — loads CSV files into SQL staging tables

3\. `sp\_cac\_master` — applies CAC Master transformation logic

4\. Copy Activity — writes final output back to Data Lake processed container



\## Key Business Logic

\- Upfront payment calculated by sales channel (Consumer, SME, SFDC/Mass)

\- Initial debt = device cost minus upfront payment (ex-VAT)

\- Monthly CAC = initial debt divided by contract term

\- Exception handling — Invalid Handset, Device Cost, Upfront Payment, Contract Term

\- Schedule status — Open (valid record) or Closed (exception exists)



\## Repository Structure

├── sql/



│   ├── create\_tables.sql



│   └── stored\_procedures.sql



├── adf/



│   └── pipeline and dataset JSON files



├── screenshots/



│   └── pipeline run and dashboard screenshots



└── README.md



\## Related Project

This project is the Azure implementation of the same pipeline built with dbt and BigQuery:

github.com/JanviRajani25/cac-master-dbt



\## Author

Janvi Rajani

\- LinkedIn: linkedin.com/in/jrajani-bi

\- GitHub: github.com/JanviRajani25

