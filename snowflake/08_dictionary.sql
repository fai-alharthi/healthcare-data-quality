-- 08_dictionary.sql : data dictionary (table and column comments)
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE dq_wh;
USE DATABASE healthcare_dq;

COMMENT ON DATABASE healthcare_dq IS 'Healthcare data quality and governance project (DAMA-DMBOK)';
COMMENT ON SCHEMA healthcare_dq.raw        IS 'Raw patient data as loaded';
COMMENT ON SCHEMA healthcare_dq.dq         IS 'Rules, results, quarantine and monitoring';
COMMENT ON SCHEMA healthcare_dq.governance IS 'Tags, masking policies and audit views';

COMMENT ON TABLE healthcare_dq.raw.healthcare_raw  IS 'Original CSV load, 55,500 rows, untouched';
COMMENT ON TABLE healthcare_dq.raw.healthcare_base IS 'Raw data plus row_id; target of corrections and masking tags';
COMMENT ON VIEW  healthcare_dq.dq.dq_source        IS 'Standardized column names that the rules read from';
COMMENT ON TABLE healthcare_dq.dq.dq_rules         IS 'Metadata-driven rules: rule_predicate TRUE means a bad record';
COMMENT ON TABLE healthcare_dq.dq.dq_results       IS 'Latest run: failed records and pass rate per rule';
COMMENT ON TABLE healthcare_dq.dq.healthcare_quarantine IS 'Bad records isolated for review, never deleted';
COMMENT ON TABLE healthcare_dq.dq.dq_snapshot      IS 'Before and After ETL violation counts per rule';
COMMENT ON TABLE healthcare_dq.dq.dq_run_log       IS 'One row per scheduled run: quality score and status';
COMMENT ON VIEW  healthcare_dq.governance.v_sensitive_access IS 'Audit: who accessed sensitive columns (ACCESS_HISTORY)';

COMMENT ON COLUMN healthcare_dq.raw.healthcare_base.row_id             IS 'Unique row identifier added during load';
COMMENT ON COLUMN healthcare_dq.raw.healthcare_base.name               IS 'Patient full name (PHI, masked)';
COMMENT ON COLUMN healthcare_dq.raw.healthcare_base.age                IS 'Patient age in years';
COMMENT ON COLUMN healthcare_dq.raw.healthcare_base.gender             IS 'Patient gender';
COMMENT ON COLUMN healthcare_dq.raw.healthcare_base.blood_type         IS 'Patient blood type';
COMMENT ON COLUMN healthcare_dq.raw.healthcare_base.medical_condition  IS 'Primary diagnosis (PII, masked)';
COMMENT ON COLUMN healthcare_dq.raw.healthcare_base.date_of_admission  IS 'Date the patient was admitted';
COMMENT ON COLUMN healthcare_dq.raw.healthcare_base.doctor             IS 'Treating doctor (PII, masked)';
COMMENT ON COLUMN healthcare_dq.raw.healthcare_base.hospital           IS 'Hospital name';
COMMENT ON COLUMN healthcare_dq.raw.healthcare_base.insurance_provider IS 'Insurance company';
COMMENT ON COLUMN healthcare_dq.raw.healthcare_base.billing_amount     IS 'Amount billed for the stay';
COMMENT ON COLUMN healthcare_dq.raw.healthcare_base.room_number        IS 'Room number';
COMMENT ON COLUMN healthcare_dq.raw.healthcare_base.admission_type     IS 'Elective, urgent or emergency';
COMMENT ON COLUMN healthcare_dq.raw.healthcare_base.discharge_date     IS 'Date the patient was discharged';
COMMENT ON COLUMN healthcare_dq.raw.healthcare_base.medication         IS 'Prescribed medication (PII, masked)';
COMMENT ON COLUMN healthcare_dq.raw.healthcare_base.test_results       IS 'Test outcome (PII, masked)';

SELECT table_name, column_name, data_type, comment
FROM healthcare_dq.information_schema.columns
WHERE table_schema IN ('RAW', 'DQ') AND comment IS NOT NULL
ORDER BY table_schema, table_name, ordinal_position;
