-- test_masking.sql : run each statement separately (Ctrl+Enter), do NOT use Run all
-- A) Analyst sees masked values
USE ROLE dq_analyst;
USE SECONDARY ROLES NONE;
USE WAREHOUSE dq_wh;
SELECT PatientName, Doctor, MedicalCondition, Age FROM healthcare_dq.dq.dq_source LIMIT 5;

-- B) Steward sees real values
USE ROLE dq_steward;
SELECT PatientName, Doctor, MedicalCondition, Age FROM healthcare_dq.dq.dq_source LIMIT 5;

-- C) Back to normal
USE SECONDARY ROLES ALL;
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE dq_wh;
