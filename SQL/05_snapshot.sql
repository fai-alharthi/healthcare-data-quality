-- 05_snapshot.sql
-- Stores Before/After ETL results for the dashboard comparison.

USE healthcare;

DROP TABLE IF EXISTS dq_snapshot;

CREATE TABLE dq_snapshot (
  snapshot_id INT AUTO_INCREMENT PRIMARY KEY,
  stage VARCHAR(20),
  rule_is INT,
  dimension VARCHAR(50),
  total_records INT,
  failed_records INT,
  pass_rate_pct DECIMAL(5,2)
);

-- Baseline from the first data-quality run (before ETL corrections)
INSERT INTO dq_snapshot (stage, rule_id, dimension, total_records, failed_records, pass_rate_pct) VALUES
('Before ETL', 1, 'Accuracy',           55500, 0,     100.00),
('Before ETL', 2, 'Validity',           55500, 108,   99.81),
('Before ETL', 3, 'Validity',           55500, 0,     100.00),
('Before ETL', 4, 'Uniqueness',         55500, 534,   99.04),
('Before ETL', 5, 'Consistency',        55500, 55467, 0.06),
('Before ETL', 6, 'Comprehensiveness',  55500, 0,     100.00),
('Before ETL', 7, 'Relevance',          55500, 0,     100.00),
('Before ETL', 8, 'Timeliness',         55500, 55500, 0.00);

-- After ETL: run ONLY after the Python ETL finished and 06_run_checks.sql was re-run.
-- INSERT INTO dq_snapshot (stage, rule_id, dimension, total_records, failed_records, pass_rate_pct)
-- SELECT 'After ETL', rule_id,
--        CASE WHEN dimension = 'uniqueness' THEN 'Uniqueness' ELSE dimension END,
--        total_records, failed_records, pass_rate_pct
-- FROM dq_results;

-- Verification
SELECT stage, COUNT(*) AS n, SUM(failed_records) AS total_violations
FROM dq_snapshot 
GROUP BY stage;