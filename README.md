# Healthcare Data Quality Assessment (DAMA-DMBOK)

An end-to-end quality project on a public healthcare dataset (55,500 records, 15 columns). It uses a **metadata-driven rules engine in MySQL**, a **Python ETL** that fixes what can be fixed safely, and a **Power BI dashboard** that compares quality **before vs after** the cleaning.

## Dashboard 

| Metric | Before ETL | After ETL |
|--------|-----------|-----------|
| Total rule violations | 111,609 | 56,034 (**-49.8%**) |
| Quality score (hard rules) | 99.77% | 99.81% |

- Records excluded (hard rules): **640** 
- Clean records: **98.85%**
- Auto-corrected: **55,575** (55,467 name casing + 108 negative billing amounts)
- Needs manual review: **56,034** (55,500 stale records + 534 duplicates)

## Approach 

1. **Rules as data**: every rule lives in the `dq_rules` table (code, DAMA dimension, rejection reason, SQL predicate, hard/informational). Adding a rule = inserting a row, no code change.
2. **Dynamic engine**: the stored procedure `sp_run_dq_checks` loops over active rules and builds the checks with dynamic SQL.
3. **Isolate, never delete**: bad records go to `healthcare_quarantine` with the reason and a status (`pending_review`, `corrected`, `needs_manual_review`).
4. **Python ETL** (Extractor, Validator, Corrector, Reloader): fixes name casing and negative billing amounts; everything else is routed to manual review.
5. **Before/After snapshot** in `dq_snapshot` feeds the Power BI report.

### DAMA-DMBOK dimensions covered

Accuracy, Validity, Uniqueness, Comprehensiveness (hard rules: the record is excluded) and Consistency, Relevance, Timeliness (informational rules: the record is flagged only).

## Tech Stack

MySQL 8 (Workbench), Python (mysql-connector-python, pandas), Jupyter, Power BI Desktop, DAX.

## Repository Structure

```
healthcare-data-quality/
├── README.md
├── .gitignore
├── sql/
│ ├── 01_schema.sql # dq_rules, dq_results, healthcare_quarantine tables
│ ├── 02_functions.sql # fn_title_case() function + dq_source view
│ ├── 03_seed_rules.sql # The 8 metadata-driven data quality rules
│ ├── 04_metadata_engine.sql # sp_run_dq_checks stored procedure (dynamic SQL)
│ ├── 05_snapshot.sql # dq_snapshot table (Before vs After ETL results)
│ └── 06_run_checks.sql # Truncates results, runs the checks, shows output
├── python/
│ ├── healthcare_etl.ipynb # Extractor / Validator / Corrector / Reloader
│ └── requirements.txt
├── dashboard/
│ ├── healthcare_dq.pbix # Power BI report
│ └── dashboard_main.png # Dashboard screenshot
└── docs/
└── rules_catalog.md # Description of every rule
```

## How to Run

1. Download the dataset from Kaggle: `prasad22/healthcare-dataset` and import it into MySQL as `healthcare.healthcare_dataset`.
2. Add a row id: `ALTER TABLE healthcare_dataset ADD COLUMN row_id INT AUTO_INCREMENT PRIMARY KEY;`
3. Run the SQL files in order: `01` to `06` (folder `sql/`).
4. Install the Python packages: `pip install -r python/requirements.txt`
5. Open `python/healthcare_etl.ipynb`, set your MySQL password in the connection cell, and run it.
6. Re-run `06_run_checks.sql`, then run the commented "After ETL" block in `05_snapshot.sql` once.
7. Open `dashboard/healthcare_dq.pbix` in Power BI Desktop and refresh.

## Notes

- The dataset is public and synthetic (Kaggle). No real patient data is included.
- Credentials are not stored in this repository.
