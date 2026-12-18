USE ROLE ACCOUNTADMIN;
USE WAREHOUSE dq_wh;
USE DATABASE healthcare_dq;

CREATE OR REPLACE TABLE raw.healthcare_raw (
    name               VARCHAR,
    age                INT,
    gender             VARCHAR,
    blood_type         VARCHAR,
    medical_condition  VARCHAR,
    date_of_admission  DATE,
    doctor             VARCHAR,
    hospital           VARCHAR,
    insurance_provider VARCHAR,
    billing_amount     NUMBER(18,2),
    room_number        INT,
    admission_type     VARCHAR,
    discharge_date     DATE,
    medication         VARCHAR,
    test_results       VARCHAR,
)

CREATE OR REPLACE TABLE raw.healthcare_base AS
SELECT ROW_NUMBER() OVER (ORDER BY name, date_of_admission) AS row_id, *
FROM raw.healthcare_raw;

CREATE OR REPLACE VIEW dq.dq_source AS
SELECT
       name               AS PatientName,
       age                AS Age,
       gender             AS Gender,
       blood_type         AS BloodType,
       medical_condition  AS MedicalCondition,
       date_of_admission  AS DateofAdmission,
       doctor             AS Doctor,
       hospital           AS Hospital,
       insurance_provider AS InsuranceProvider,
       billing_amount     AS BillingAmount,
       room_number        AS RoomNumber,
       admission_type     AS AdmissionType,
       discharge_date     AS DischargeDate,
       medication         AS Medication,
       test_results       AS TestResults,
       row_id
FROM raw.healthcare_base;

SELECT 'raw rows'   AS check_name, COUNT(*) AS value FROM raw.healthcare_raw
UNION ALL SELECT 'bass rows',   COUNT(*) FROM raw.healthcare_base
UNION ALL SELECT 'view rows',   COUNT(*) FROM dq.dq_source
UNION ALL SELECT 'unique ids',  COUNT(DISTINCT row_id) FROM raw.healthcare_base;