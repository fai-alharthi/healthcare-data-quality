-- 02_functions.sql
-- Helper function and the view the rules run against
 
Use healthcare;

DELIMITER $$ 
DROP FUNCTION IF EXISTS fn_title_case$$
CREATE FUNCTION fn_title_case(input_str VARCHAR(255))
RETURNS VARCHAR(255)
DETERMINISTIC
BEGIN
    DECLARE result VARCHAR(255) DEFAULT '';
    DECLARE remaining VARCHAR(255);
    DECLARE word VARCHAR(255);
    DECLARE space_pos INT;
    SET remaining = TRIM(input_str);
    WHILE LENGTH(remaining) > 0 DO
		SET space_pos = LOCATE(' ', remaining);
        IF space_pos = 0 THEN
            SET word = remaining;
            SET remaining = '';
		else 
           SET word = SUBSTRING(remaining, 1, space_pos - 1);
           SET remaining = SUBSTRING(remaining, space_pos +1);
		END IF;
        IF LENGTH(word) > 0 THEN
			SET result = CONCAT(result, IF(RESULT = '', '', ' '), UPPER(LEFT(word,1)), LOWER(SUBSTRING(word,2)));
		END IF;
	END WHILE;
    RETURN result;
END$$
DELIMITER ;

CREATE OR REPLACE VIEW dq_source AS
SELECT
    row_id,
    Name AS PatientName,
    Age,
    Gender,
    `Blood Type` AS BloodType,
    `Medical Condition` AS MedicalCondition,
    `Date of Admission` AS DateofAdmission,
    Doctor,
    Hospital,
    `Insurance Provider` AS InsuranceProvider,
    `Billing Amount` AS BillingAmount,
    `Room Number` AS RoomNumber,
    `Admission Type` AS AdmissionType,
    `Discharge Date` AS DischargeDate,
    Medication,
    `Test Results` AS TestResults
FROM healthcare_dataset;