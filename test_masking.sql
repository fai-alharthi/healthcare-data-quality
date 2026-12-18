USE ROLE dq_analyst;
USE SECONDARY ROLES NONE;
USE WAREHOUSE dq_wh;
SELECT PatientName, Doctor, MedicalCondition, Age FROM healthcare_dq.dq.dq_source LIMIT 5;

USE ROLE dq_steward;
SELECT PatientName, Doctor, MedicalCondition, Age FROM healthcare_dq.dq.dq_source LIMIT 5;

USE SECONDARY ROLES ALL;
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE dq_wh;