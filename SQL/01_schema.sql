Use healthcare;
DROP TABLE IF EXISTS dq_results;
DROP TABLE IF EXISTS dq_rules;

CREATE TABLE dq_rules (
	rule_id          INT AUTO_INCREMENT PRIMARY KEY,
    rule_code        VARCHAR(50) UNIQUE,
    dimension        VARCHAR(50),
    rejection_reason VARCHAR(255),
    rule_predicate   TEXT,
    is_hard_rule     BOOLEAN DEFAULT TRUE,
    severity         VARCHAR(10) DEFAULT 'Medium',
    is_active        BOOLEAN DEFAULT TRUE,
    created_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE dq_results (
    result_id      INT AUTO_INCREMENT PrIMARY KEY,
    rule_id        INT,
    dimension      VARCHAR(50),
    total_records  INT,
    failed_records INT,
    pass_rate_pct  DECIMAL(5,2),
    run_at         TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (rule_id) REFERENCES dq_rules(rule_id)
);

CREATE TABLE healthcare_quarantine (
    quarantine_id            INT AUTO_INCREMENT PRIMARY KEY,
    source_row_id            INT NOT NULL,
    original_name            VARCHAR(150),
    original_age             INT,
    original_billing_amount  DECIMAL(10,2),
    original_test_results    VARCHAR(50),
    rejection_reason_reason  VARCHAR(255) NOT NULL,
    quarantined_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status                   VARCHAR(20) DEFAULT 'pending_review'
);

