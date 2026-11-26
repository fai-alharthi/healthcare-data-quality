-- 03_seed_rules.sql
-- The 8 data quality rules (predicate TRUE = bad record).
USE healthcare;

INSERT INTO dq_rules (rule_code, dimension, rejection_reason, rule_predicate, is_hard_rule)
VALUES ('ACC_AGE', 'Accuracy', 'Invalid age (outside 0-120 range)', 'Age < 0 OR Age > 120', TRUE);
 
INSERT INTO dq_rules (rule_code, dimension, rejection_reason, rule_predicate, is_hard_rule)
VALUES ('VAL_BILLING', 'Validity', 'Negative billing amount', 'BillingAmount < 0', TRUE);

INSERT INTO dq_rules (rule_code, dimension, rejection_reason, rule_predicate, is_hard_rule)
VALUES('VAL_TESTRESULTS', 'Validity', 'Invalid Test Results category', 'TestResults NOT IN (''Normal'',''Abnormal'',''Inconclusive'')', TRUE);

INSERT INTO dq_rules (rule_code, dimension, rejection_reason, rule_predicate, is_hard_rule)
VALUES('UNIQ_DUP', 'Uniqueness', 'Duplicate record (extra copy)', 'row_id IN (SELECT row_id FROM (SELECT row_id, ROW_NUMBER() OVER (PARTITION BY PatientName,Age,Gender,BloodType,MedicalCondition,DateofAdmission,Doctor,Hospital,InsuranceProvider,BillingAmount,RoomNumber,AdmissionType,DischargeDate,Medication,TestResults ORDER BY row_id) AS rn FROM dq_source) t WHERE rn > 1)', TRUE);

INSERT INTO dq_rules (rule_code, dimension, rejection_reason, rule_predicate, is_hard_rule)
VALUES('CONS_NAMECASE', 'Consistency', 'Inconsistent name casing', 'BINARY PatientName <> BINARY fn_title_case(PatientName)', FALSE);

INSERT INTO dq_rules (rule_code, dimension, rejection_reason, rule_predicate, is_hard_rule)
VALUES('COMP_MISSING', 'Comprehensiveness', 'Missing required field (Name/Age/Billing/Condition)', 'PatientName IS NULL OR TRIM(PatientName)='''' OR Age IS NULL OR BillingAmount IS NULL OR MedicalCondition IS NULL OR TRIM(MedicalCondition)=''''', TRUE);

INSERT INTO dq_rules (rule_code, dimension, rejection_reason, rule_predicate, is_hard_rule)
VALUES('REL_PLACEHOLDER', 'Relevance', 'Non-informative placeholder value in Medical Condition', 'MedicalCondition IN (''Unknown'',''N/A'',''Other'',''Test'','''')', FALSE);

INSERT INTO dq_rules (rule_code, dimension, rejection_reason, rule_predicate, is_hard_rule)
VALUES('TIME_STALE', 'Timeliness', 'Stale record (admission older than 2 years)', 'DATEDIFF(CURDATE(), DateofAdmission) > 730', FALSE);
