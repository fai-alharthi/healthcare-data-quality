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

## How to Run
1. Download the dataset from Kaggle: `prasad22/healthcare-dataset` and import it into MySQL as `healthcare.healthcare_dataset`.
2. Add a row id: `ALTER TABLE healthcare_dataset ADD COLUMN row_id INT AUTO_INCREMENT PRIMARY KEY;`
3. Run the SQL files in order: `01` to `06` (folder `SQL/`).
4. Install the Python packages: `pip install -r Python/requirements.txt`
5. Open `Python/healthcare_etl.ipynb`, set your MySQL password in the connection cell, and run it.
6. Re-run `06_run_checks.sql`, then run the commented "After ETL" block in `05_snapshot.sql` once.
7. Open `dashboard/healthcare_dq.pbix` in Power BI Desktop and refresh.

## Why I Built This
I wanted to practice data quality the way it is done in real teams: rules
stored as data instead of hard-coded checks, and bad records isolated
instead of deleted.

## Challenges I Faced
- Counting results correctly: running the checks twice doubled the numbers,
so I made the run idempotent (TRUNCATE before each run).
- Name casing: MySQL comparisons ignore case by default, so I used BINARY.
- The ETL crashed when there were 0 pending records, so I initialized all
counters at the start.

## ❄️ Snowflake Implementation

The same framework rebuilt in Snowflake with enterprise governance (requires **Enterprise edition**).
Result matches MySQL: **111,609 → 56,034 violations (-49.8%)**.

| Rule | Before | After |
|---|---:|---:|
| CONS_NAMECASE | 55,467 | 0 |
| VAL_BILLING | 108 | 0 |
| UNIQ_DUP | 534 | 534 |
| TIME_OLD | 55,500 | 55,500 |
| **Total** | **111,609** | **56,034** |

> **Why only -49.8%?** 55,500 of the remaining violations come from `TIME_OLD`, an informational
> timeliness rule: the dataset is historical, so every record is older than two years by design.
> All fixable issues were corrected (100%); the only hard-rule violations left are 534 duplicates,
> quarantined for manual review.

**Governance:** RBAC role hierarchy (`dq_analyst` → `dq_steward` → `dq_engineer`), tag-based dynamic
masking for PHI/PII, hourly monitoring Task with alert below 99.5%, `ACCESS_HISTORY` audit view,
and a data dictionary (`docs/data_dictionary.csv`).

| Analyst (masked) | Steward (full access) |
|---|---|
| ![Analyst](docs/screenshots/masking_analyst.png) | ![Steward](docs/screenshots/masking_steward.png) |

**How to run:** in a Snowflake Enterprise account, run the files in `snowflake/` in order
(`00_setup.sql` → `08_dictionary.sql`). Load the CSV via Snowsight in step 02, and replace
`YOUR_USER` in `01_roles.sql`. Suspend the Task after testing to save credits.
