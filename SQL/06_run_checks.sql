-- 06_run_checks.sql
-- Re-run the DQ engine (truncate first to avoid duplicate rows).

USE healthcare;

TRUNCATE TABLE dq_results;
CALL sp_run_dq_checks();

SELECT rule_id, dimension, total_records, failed_records, pass_rate_pct
FROM dq_results ORDER BY rule_id;