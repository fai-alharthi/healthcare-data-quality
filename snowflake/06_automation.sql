-- 06_automation.sql : run log, scheduled procedure, hourly Task
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE dq_wh;
USE DATABASE healthcare_dq;

CREATE OR REPLACE TABLE dq.dq_run_log (
    run_id             INT AUTOINCREMENT,
    run_at             TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    quality_score_hard NUMBER(6,2),
    total_violations   INT,
    status             VARCHAR
);

CREATE OR REPLACE PROCEDURE dq.sp_scheduled_dq_run()
RETURNS VARCHAR
LANGUAGE SQL
AS
$$
DECLARE
    v_score  NUMBER(6,2);
    v_total  INT;
    v_status VARCHAR;
BEGIN
    CALL healthcare_dq.dq.sp_run_dq_checks();

    -- Score = average pass rate of the hard rules only
    SELECT ROUND(AVG(res.pass_rate_pct), 2)
      INTO :v_score
      FROM healthcare_dq.dq.dq_results res
      JOIN healthcare_dq.dq.dq_rules   r ON r.rule_id = res.rule_id
     WHERE r.is_hard_rule = TRUE;

    SELECT SUM(failed_records) INTO :v_total FROM healthcare_dq.dq.dq_results;

    v_status := IFF(:v_score < 99.5, 'ALERT', 'OK');

    INSERT INTO healthcare_dq.dq.dq_run_log (quality_score_hard, total_violations, status)
    VALUES (:v_score, :v_total, :v_status);

    RETURN v_status;
END;
$$;

-- Created SUSPENDED (no cost). Test once with EXECUTE TASK.
CREATE OR REPLACE TASK dq.task_hourly_dq_check
    WAREHOUSE = dq_wh
    SCHEDULE  = '60 MINUTE'
AS
    CALL healthcare_dq.dq.sp_scheduled_dq_run();

CALL dq.sp_scheduled_dq_run();
SELECT * FROM dq.dq_run_log ORDER BY run_id DESC;

-- Optional: run the Task once, then check its history
-- EXECUTE TASK healthcare_dq.dq.task_hourly_dq_check;
-- SELECT name, state, error_message, scheduled_time
-- FROM TABLE(healthcare_dq.information_schema.task_history(task_name => 'TASK_HOURLY_DQ_CHECK'))
-- ORDER BY scheduled_time DESC LIMIT 5;

-- To run hourly:  ALTER TASK dq.task_hourly_dq_check RESUME;
-- IMPORTANT: stop it after testing to save credits:
-- ALTER TASK dq.task_hourly_dq_check SUSPEND;
