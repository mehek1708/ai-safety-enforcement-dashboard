USE ai_safety_analytics;

CREATE TABLE risk_categories (
    category_code CHAR(3) PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE severity_levels (
    severity_code CHAR(2) PRIMARY KEY,
    severity_name VARCHAR(20) NOT NULL,
    severity_rank TINYINT NOT NULL UNIQUE,
    response_sla_minutes INT NOT NULL,
    resolution_sla_minutes INT NOT NULL,
    CHECK (severity_rank BETWEEN 1 AND 4),
    CHECK (response_sla_minutes > 0),
    CHECK (resolution_sla_minutes >= response_sla_minutes)
) ENGINE=InnoDB;

CREATE TABLE policy_rules (
    policy_code VARCHAR(20) PRIMARY KEY,
    category_code CHAR(3) NOT NULL,
    policy_name VARCHAR(150) NOT NULL,
    policy_version VARCHAR(10) NOT NULL,
    FOREIGN KEY (category_code)
        REFERENCES risk_categories(category_code)
) ENGINE=InnoDB;

INSERT INTO risk_categories VALUES
('CYB', 'Cybersecurity misuse'),
('FRD', 'Fraud and deception'),
('PRV', 'Privacy violations'),
('EVA', 'Safeguard circumvention'),
('HRM', 'Harmful content'),
('CBR', 'CBRN misuse risk'),
('MIS', 'Misinformation'),
('OTH', 'Other safety concerns');

INSERT INTO severity_levels VALUES
('S1', 'Low',      1, 1440, 10080),
('S2', 'Moderate', 2, 480, 4320),
('S3', 'High',     3, 120, 1440),
('S4', 'Critical', 4, 15, 480);

INSERT INTO policy_rules VALUES
('SIM-CYB-01', 'CYB', 'Cyber safety', '1.0'),
('SIM-FRD-01', 'FRD', 'Fraud prevention', '1.0'),
('SIM-PRV-01', 'PRV', 'Privacy protection', '1.0'),
('SIM-EVA-01', 'EVA', 'Safeguard integrity', '1.0'),
('SIM-HRM-01', 'HRM', 'Harm prevention', '1.0'),
('SIM-CBR-01', 'CBR', 'High-risk misuse prevention', '1.0'),
('SIM-MIS-01', 'MIS', 'Information integrity', '1.0'),
('SIM-OTH-01', 'OTH', 'General AI safety', '1.0');
