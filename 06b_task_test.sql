USE ROLE ACCOUNTADMIN;
USE WAREHOUSE dq_wh;
SHOW TASKS IN SCHEMA healthcare_dq.dq;

CREATE OR REPLACE TASK healthcare_dq.dq.task_hourly_dq_check
    WAREHOUSE = dq_wh
    SCHEDULE = '60 MINUTE'
AS 
    CALL healthcare_dq.dq.sp_scheduled_dq_run();

EXECUTE TASK healthcare_dq.dq.task_hourly_dq_check;

SELECT name, state, error_message, scheduled_time
FROM TABLE(healthcare_dq.information_schema.task_history(
        task_name => 'TASK_HOURLY_DQ_CHECK'))
ORDER BY scheduled_time DESC
LIMIT 5;

SHOW TASKS IN SCHEMA healthcare_dq.dq;

ALTER TASK healthcare_dq.dq.task_hourly_dq_check SUSPEND;