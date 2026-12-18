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
     v_score NUMBER(6,2);
     v_viol  INT;
     v_status VARCHAR;
BEGIN
    CALL healthcare_dq.dq.sp_run_dq_checks();

    SELECT ROUND(AVG(res.pass_rate_pct), 2) 
      INTO :v_score
      FROM healthcare_dq.dq.dq_results res 
      JOIN healthcare_dq.dq.dq_rules   r ON r.rule_id = res.rule_id
    WHERE r.is_hard_rule = TRUE;

    SELECT SUM(failed_records) 
      INTO :v_viol 
      FROM healthcare_dq.dq.dq_results;
    
    v_status := IFF(:v_score < 99.5, 'ALERT', 'OK');

    INSERT INTO healthcare_dq.dq.dq_run_log (quality_score_hard, total_violations, status)
    VALUES (:v_score, :v_viol, :v_status);

    RETURN v_status;
END;
$$;

CREATE OR REPLACE TASK task_hourly_dq_check
    WAREHOUSE = dq_wh
    SCHEDULE  = '60 MINUTE'
AS 
    CALL healthcare_dq.dq.sp_scheduled_dq_run();

CALL dq.sp_scheduled_dq_run();

SELECT * FROM dq.dq_run_log ORDER BY run_id DESC;
