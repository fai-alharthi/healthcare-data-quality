-- 04_metadata_engine.sql
-- Metadata-driven engine: runs every active rule via dynamic SQL.

USE healthcare;

DELIMITER $$
CREATE PROCEDURE sp_run_dq_checks()
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE v_rule_id INT;
    DECLARE v_predicate TEXT;
    DECLARE v_reason VARCHAR(255);
    DECLARE v_dimension VARCHAR(50);
    
    DECLARE cur CURSOR FOR
		SELECT rule_id, rule_predicate, rejection_reason, dimension
        FROM dq_rules WHERE is_active = TRUE;
	DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;
    
    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO v_rule_id, v_predicate, v_reason, v_dimension;
        IF done THEN 
            LEAVE read_loop;
		END IF;
        
        SET @sql = CONCAT('INSERT INTO healthcare_quarantine (source_row_id, original_name, original_age, original_billing_amount, original_test_results, rejection_reason) SELECT row_id, PatientName, Age, BillingAmount, TestResults, ''', v_reason,  ''' FROM dq_source WHERE (', v_predicate, ') AND row_id NOT IN (SELECT source_row_id FROM healthcare_quarantine WHERE rejection_reason = ''', v_reason, ''')');
        PREPARE stmt FROM @sql;
        EXECUTE stmt;
        DEALLOCATE PREPARE stmt;
        
        SET @sql2 = CONCAT('INSERT INTO dq_results (rule_id, dimension, total_records, failed_records, pass_rate_pct) SELECT ', v_rule_id, ', ''', v_dimension, ''', (SELECT COUNT(*) FROM dq_source), (SELECT COUNT(*) FROM dq_source WHERE ', v_predicate, '), ROUND(100 - ((SELECT COUNT(*) FROM dq_source WHERE ', v_predicate, ') / (SELECT COUNT(*) FROM dq_source) * 100), 2)');
        PREPARE stmt2 FROM @sql2;
        EXECUTE stmt2;
        DEALLOCATE PREPARE stmt2;
        
	END LOOP;
    CLOSE cur;
END$$
DELIMITER ;