-- 03_tags_masking.sql : sensitivity tag + tag-based masking policy (Enterprise)
USE ROLE ACCOUNTADMIN;
USE WAREHOUSE dq_wh;
USE DATABASE healthcare_dq;

-- Run once. A tag bound to a masking policy cannot be replaced, so this file uses IF NOT EXISTS.
-- To rebuild from scratch, first run:
--   ALTER TAG governance.sensitivity UNSET MASKING POLICY governance.mask_string;
-- To change the policy logic later, use ALTER MASKING POLICY ... SET BODY.

CREATE TAG IF NOT EXISTS governance.sensitivity
    ALLOWED_VALUES 'PHI', 'PII', 'PUBLIC'
    COMMENT = 'Data sensitivity classification';

CREATE MASKING POLICY IF NOT EXISTS governance.mask_string AS (val STRING)
RETURNS STRING ->
    CASE
        WHEN IS_ROLE_IN_SESSION('DQ_STEWARD')
          OR IS_ROLE_IN_SESSION('ACCOUNTADMIN')                THEN val
        WHEN val IS NULL                                       THEN NULL
        WHEN SYSTEM$GET_TAG_ON_CURRENT_COLUMN('healthcare_dq.governance.sensitivity') = 'PHI'
                                                               THEN LEFT(val, 1) || '***'
        WHEN SYSTEM$GET_TAG_ON_CURRENT_COLUMN('healthcare_dq.governance.sensitivity') = 'PII'
                                                               THEN '***'
        ELSE val
    END;

-- One binding: every STRING column carrying the tag is masked
-- (errors with 'already set' if run a second time: safe to ignore)
ALTER TAG governance.sensitivity SET MASKING POLICY governance.mask_string;

ALTER TABLE raw.healthcare_base MODIFY COLUMN name              SET TAG governance.sensitivity = 'PHI';
ALTER TABLE raw.healthcare_base MODIFY COLUMN doctor            SET TAG governance.sensitivity = 'PII';
ALTER TABLE raw.healthcare_base MODIFY COLUMN medical_condition SET TAG governance.sensitivity = 'PII';
ALTER TABLE raw.healthcare_base MODIFY COLUMN medication        SET TAG governance.sensitivity = 'PII';
ALTER TABLE raw.healthcare_base MODIFY COLUMN test_results      SET TAG governance.sensitivity = 'PII';

SELECT object_name, column_name, tag_value
FROM TABLE(healthcare_dq.information_schema.tag_references_all_columns(
        'healthcare_dq.raw.healthcare_base', 'table'))
WHERE tag_name = 'SENSITIVITY'
ORDER BY column_name;
