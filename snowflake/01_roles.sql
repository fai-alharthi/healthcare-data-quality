-- 01_roles.sql : RBAC roles and grants
USE ROLE ACCOUNTADMIN;

CREATE ROLE IF NOT EXISTS dq_analyst  COMMENT = 'Read masked data only';
CREATE ROLE IF NOT EXISTS dq_steward  COMMENT = 'Sees unmasked data, reviews quarantine';
CREATE ROLE IF NOT EXISTS dq_engineer COMMENT = 'Builds and runs the DQ pipeline';

-- Hierarchy: analyst -> steward -> engineer
GRANT ROLE dq_analyst TO ROLE dq_steward;
GRANT ROLE dq_steward TO ROLE dq_engineer;

-- Replace YOUR_USER with your Snowflake user name
GRANT ROLE dq_analyst  TO USER YOUR_USER;
GRANT ROLE dq_steward  TO USER YOUR_USER;
GRANT ROLE dq_engineer TO USER YOUR_USER;

GRANT USAGE ON WAREHOUSE dq_wh        TO ROLE dq_analyst;
GRANT USAGE ON DATABASE healthcare_dq TO ROLE dq_analyst;

GRANT USAGE ON SCHEMA healthcare_dq.dq         TO ROLE dq_analyst;
GRANT USAGE ON SCHEMA healthcare_dq.governance TO ROLE dq_analyst;
GRANT USAGE ON SCHEMA healthcare_dq.raw        TO ROLE dq_engineer;

-- Analysts read views only (masked); stewards read tables
GRANT SELECT ON FUTURE VIEWS  IN SCHEMA healthcare_dq.dq TO ROLE dq_analyst;
GRANT SELECT ON FUTURE TABLES IN SCHEMA healthcare_dq.dq TO ROLE dq_steward;

GRANT ALL PRIVILEGES ON SCHEMA healthcare_dq.raw        TO ROLE dq_engineer;
GRANT ALL PRIVILEGES ON SCHEMA healthcare_dq.dq         TO ROLE dq_engineer;
GRANT ALL PRIVILEGES ON SCHEMA healthcare_dq.governance TO ROLE dq_engineer;

SHOW GRANTS TO ROLE dq_analyst;
