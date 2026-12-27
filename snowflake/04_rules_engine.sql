-- 04_rules_engine.sql : metadata-driven rules, results, quarantine, engine
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE dq_wh;
USE DATABASE healthcare_dq;
USE SCHEMA dq;

CREATE OR REPLACE TABLE dq.dq_rules (
    rule_id          INT AUTOINCREMENT PRIMARY KEY,
    rule_code        VARCHAR UNIQUE,
    dimension        VARCHAR,
    rejection_reason VARCHAR,
    rule_predicate   VARCHAR,   -- TRUE = bad record
    is_hard_rule     BOOLEAN DEFAULT TRUE,
    is_active        BOOLEAN DEFAULT TRUE
);

INSERT INTO dq.dq_rules (rule_code, dimension, rejection_reason, rule_predicate, is_hard_rule)
SELECT $1, $2, $3, $4, $5 FROM VALUES
 ('ACC_AGE',         'Accuracy',     'Age outside 0-120',
  $$Age < 0 OR Age > 120$$, TRUE),
 ('VAL_BILLING',     'Validity',     'Negative billing amount',
  $$BillingAmount < 0$$, TRUE),
 ('VAL_TESTRESULTS', 'Validity',     'Invalid test result value',
  $$TestResults NOT IN ('Normal','Abnormal','Inconclusive')$$, TRUE),
 ('UNIQ_DUP',        'Uniqueness',   'Duplicate record',
  $$row_id IN (SELECT row_id FROM (SELECT row_id, ROW_NUMBER() OVER (PARTITION BY PatientName,Age,Gender,BloodType,MedicalCondition,DateofAdmission,Doctor,Hospital,InsuranceProvider,BillingAmount,RoomNumber,AdmissionType,DischargeDate,Medication,TestResults ORDER BY row_id) AS rn FROM healthcare_dq.dq.dq_source) t WHERE rn > 1)$$, TRUE),
 ('COMP_MISSING',    'Completeness', 'Missing mandatory field',
  $$PatientName IS NULL OR TRIM(PatientName)='' OR Age IS NULL OR BillingAmount IS NULL OR MedicalCondition IS NULL OR TRIM(MedicalCondition)=''$$, TRUE),
 ('CONS_NAMECASE',   'Consistency',  'Patient name not in standard case',
  $$PatientName <> INITCAP(PatientName)$$, FALSE),
 ('VAL_CONDITION',   'Validity',     'Placeholder medical condition',
  $$MedicalCondition IN ('Unknown','N/A','Other','Test','')$$, FALSE),
 ('TIME_OLD',        'Timeliness',   'Admission older than 2 years',
  $$DATEDIFF('day', DateofAdmission, CURRENT_DATE()) > 730$$, FALSE);

CREATE OR REPLACE TABLE dq.dq_results (
    result_id      INT AUTOINCREMENT,
    rule_id        INT,
    dimension      VARCHAR,
    total_records  INT,
    failed_records INT,
    pass_rate_pct  NUMBER(6,2),
    run_at         TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

-- Quarantine: bad records are isolated, never deleted
CREATE OR REPLACE TABLE dq.healthcare_quarantine (
    quarantine_id           INT AUTOINCREMENT,
    source_row_id           INT,
    original_name           VARCHAR,
    original_age            INT,
    original_billing_amount NUMBER(18,2),
    original_test_results   VARCHAR,
    rejection_reason        VARCHAR,
    quarantined_at          TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    status                  VARCHAR DEFAULT 'pending_review'
);

-- Engine: reads the rules table and builds the SQL dynamically
CREATE OR REPLACE PROCEDURE dq.sp_run_dq_checks()
RETURNS VARCHAR
LANGUAGE SQL
AS
$$
DECLARE
    c1 CURSOR FOR SELECT rule_id, dimension, rejection_reason, rule_predicate
                  FROM healthcare_dq.dq.dq_rules
                  WHERE is_active = TRUE ORDER BY rule_id;
    v_sql    VARCHAR;
    v_reason VARCHAR;
BEGIN
    TRUNCATE TABLE healthcare_dq.dq.dq_results;
    FOR rec IN c1 DO
        v_sql := 'INSERT INTO healthcare_dq.dq.dq_results (rule_id, dimension, total_records, failed_records, pass_rate_pct) '
              || 'SELECT ' || TO_VARCHAR(rec.rule_id) || ', ''' || rec.dimension || ''', t.total, f.failed, '
              || 'ROUND(100 * (1 - f.failed / NULLIF(t.total, 0)), 2) '
              || 'FROM (SELECT COUNT(*) AS total FROM healthcare_dq.dq.dq_source) t, '
              || '(SELECT COUNT(*) AS failed FROM healthcare_dq.dq.dq_source WHERE ' || rec.rule_predicate || ') f';
        EXECUTE IMMEDIATE :v_sql;

        v_reason := REPLACE(rec.rejection_reason, '''', '''''');
        v_sql := 'INSERT INTO healthcare_dq.dq.healthcare_quarantine '
              || '(source_row_id, original_name, original_age, original_billing_amount, original_test_results, rejection_reason) '
              || 'SELECT row_id, PatientName, Age, BillingAmount, TestResults, ''' || v_reason || ''' '
              || 'FROM healthcare_dq.dq.dq_source WHERE (' || rec.rule_predicate || ') '
              || 'AND row_id NOT IN (SELECT source_row_id FROM healthcare_dq.dq.healthcare_quarantine '
              || 'WHERE rejection_reason = ''' || v_reason || ''')';
        EXECUTE IMMEDIATE :v_sql;
    END FOR;
    RETURN 'DQ checks completed';
END;
$$;

CALL dq.sp_run_dq_checks();

-- "Before" snapshot
CREATE OR REPLACE TABLE dq.dq_snapshot (
    snapshot_label VARCHAR,
    rule_id        INT,
    dimension      VARCHAR,
    failed_records INT,
    snapshot_at    TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);

INSERT INTO dq.dq_snapshot (snapshot_label, rule_id, dimension, failed_records)
SELECT 'Before ETL', rule_id, dimension, failed_records FROM dq.dq_results;

-- Verify: expect TOTAL = 111609
SELECT COALESCE(r.rule_code, 'TOTAL') AS rule_code,
       SUM(res.failed_records)        AS failed_records
FROM dq.dq_results res
JOIN dq.dq_rules   r ON r.rule_id = res.rule_id
GROUP BY ROLLUP(r.rule_code)
ORDER BY r.rule_code NULLS LAST;
