-- 07_audit.sql : who accessed sensitive columns (Enterprise: ACCESS_HISTORY)
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE dq_wh;
USE DATABASE healthcare_dq;

CREATE OR REPLACE VIEW governance.v_sensitive_access AS
SELECT ah.query_start_time,
       ah.user_name,
       qh.role_name,
       c.value:columnName::STRING AS column_name,
       ah.query_id
FROM snowflake.account_usage.access_history ah
JOIN snowflake.account_usage.query_history  qh
  ON qh.query_id = ah.query_id,
LATERAL FLATTEN(input => ah.base_objects_accessed) b,
LATERAL FLATTEN(input => b.value:columns) c
WHERE b.value:objectName::STRING = 'HEALTHCARE_DQ.RAW.HEALTHCARE_BASE'
  AND c.value:columnName::STRING IN
      ('NAME','DOCTOR','MEDICAL_CONDITION','MEDICATION','TEST_RESULTS');

-- Note: ACCESS_HISTORY can lag behind by up to a few hours
SELECT role_name, column_name, COUNT(*) AS access_count
FROM governance.v_sensitive_access
GROUP BY role_name, column_name
ORDER BY access_count DESC;
