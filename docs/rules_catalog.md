# Data Quality Rules Catalog
 
All rules are stored in the `dq_rules` table. Each rule has a predicate that returns **TRUE when the record is bad**.

- **Hard rule**: the record is excluded (moved to quarantine).
- **Informational rule**: the record is flagged but stays in the data.

| # | Rule Code | DAMA Dimension | Type | What it checks | Predicate |
|---|-----------|----------------|------|----------------|-----------|
| 1 | ACC_AGE | Accuracy | Hard | Age is between 0 and 120 | `Age < 0 OR Age > 120` |
| 2 | VAL_BILLING | Validity | Hard | Billing amount is not negative | `BillingAmount < 0` |
| 3 | VAL_TESTRESULTS | Validity | Hard | Test result is Normal, Abnormal, or Inconclusive | `TestResults NOT IN (...)` |
| 4 | UNIQ_DUP | Uniqueness | Hard | No duplicate (extra copy) records | `ROW_NUMBER() ... > 1` |
| 5 | CONS_NAMECASE | Consistency | Info | Patient name uses Title Case | `BINARY PatientName <> BINARY fn_title_case(PatientName)` |
| 6 | COMP_MISSING | Comprehensiveness | Hard | Name, Age, Billing, Condition are not empty | `... IS NULL OR TRIM(...) = ''` |
| 7 | REL_PLACEHOLDER | Relevance | Info | Medical Condition is not a placeholder (Unknown, N/A, Other, Test) | `MedicalCondition IN (...)` |
| 8 | TIME_STALE | Timeliness | Info | Admission date is not older than 2 years | `DATEDIFF(CURDATE(), DateofAdmission) > 730` |

## Quarantine Statuses 

| Status | Meaning |
|--------|---------|
| `pending_review` | Record isolated, not yet handled |
| `corrected` | Fixed automatically by the ETL (name casing, negative billing)
| `needs_manual_review` | Cannot be fixed automatically (duplicates, stale records) |

## Key Results

| Matric | Before ETL | After ETL |
|--------|-----------|-----------|
| Total rule violations | 111,609 | 56,034 (-49.8%) |
| Quality score (hard rules) | 99.77% | 99.81% |

- Records excluded: 640
- Clean records: 98.85%
- Auto-corrected: 55,575 (55,467 name casing + 108 billing amounts)
- Needs manual review: 56,034 (55,500 timeliness + 534 duplicates)

