-- 05_corrections.sql : apply corrections, re-run checks, take "After" snapshot
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE dq_wh;
USE DATABASE healthcare_dq;

CREATE OR REPLACE PROCEDURE dq.sp_apply_corrections()
RETURNS VARCHAR
LANGUAGE SQL
AS
$$
BEGIN
    UPDATE healthcare_dq.raw.healthcare_base
    SET name = INITCAP(name)
    WHERE name <> INITCAP(name);

    UPDATE healthcare_dq.raw.healthcare_base
    SET billing_amount = ABS(billing_amount)
    WHERE billing_amount < 0;

    UPDATE healthcare_dq.dq.healthcare_quarantine
    SET status = IFF(rejection_reason IN ('Negative billing amount',
                                          'Patient name not in standard case'),
                     'corrected', 'needs_manual_review')
    WHERE status = 'pending_review';

    CALL healthcare_dq.dq.sp_run_dq_checks();

    RETURN 'Corrections applied';
END;
$$;

CALL dq.sp_apply_corrections();

INSERT INTO dq.dq_snapshot (snapshot_label, rule_id, dimension, failed_records)
SELECT 'After ETL', rule_id, dimension, failed_records
FROM dq.dq_results
WHERE NOT EXISTS (SELECT 1 FROM dq.dq_snapshot WHERE snapshot_label = 'After ETL');

-- Before vs After (expect TOTAL: 111609 -> 56034, -49.8%)
WITH t AS (
    SELECT COALESCE(r.rule_code, 'TOTAL') AS rule_code,
           SUM(IFF(s.snapshot_label = 'Before ETL', s.failed_records, 0)) AS before_etl,
           SUM(IFF(s.snapshot_label = 'After ETL',  s.failed_records, 0)) AS after_etl
    FROM dq.dq_snapshot s
    JOIN dq.dq_rules    r ON r.rule_id = s.rule_id
    GROUP BY ROLLUP(r.rule_code)
)
SELECT rule_code, before_etl, after_etl,
       ROUND(100 * (1 - after_etl / NULLIF(before_etl, 0)), 1) AS reduction_pct
FROM t
ORDER BY IFF(rule_code = 'TOTAL', 1, 0), rule_code;
