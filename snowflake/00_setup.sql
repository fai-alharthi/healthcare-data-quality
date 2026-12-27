-- 00_setup.sql : warehouse, database and schemas
USE ROLE ACCOUNTADMIN;

CREATE WAREHOUSE IF NOT EXISTS dq_wh
    WAREHOUSE_SIZE = 'XSMALL'
    AUTO_SUSPEND   = 60
    AUTO_RESUME    = TRUE;

CREATE DATABASE IF NOT EXISTS healthcare_dq;
CREATE SCHEMA IF NOT EXISTS healthcare_dq.raw;          -- raw data
CREATE SCHEMA IF NOT EXISTS healthcare_dq.dq;           -- rules, results, quarantine
CREATE SCHEMA IF NOT EXISTS healthcare_dq.governance;   -- tags, masking policies, audit

USE WAREHOUSE dq_wh;
USE DATABASE healthcare_dq;

SHOW SCHEMAS IN DATABASE healthcare_dq;
