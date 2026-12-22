USE ai_safety_analytics;

CREATE TABLE incidents (
    incident_id INT PRIMARY KEY,
    synthetic_account_id INT NOT NULL,
    category_code CHAR(3) NOT NULL,
    severity_code CHAR(2) NOT NULL,
    modality VARCHAR(20) NOT NULL
        CHECK (modality IN (
            'Text', 'Code', 'Image', 'Audio',
            'Video', 'Multimodal'
        )),
    detection_source VARCHAR(50) NOT NULL,
    detected_at DATETIME(0) NOT NULL,
    first_response_at DATETIME(0),
    resolved_at DATETIME(0),
    status VARCHAR(20) NOT NULL
        CHECK (status IN ('Open', 'In Review', 'Resolved')),
    CHECK (first_response_at >= detected_at),
    CHECK (resolved_at >= first_response_at),
    CHECK (
        (status = 'Resolved'
            AND resolved_at IS NOT NULL
            AND first_response_at IS NOT NULL)
        OR
        (status <> 'Resolved' AND resolved_at IS NULL)
    ),
    FOREIGN KEY (category_code) REFERENCES risk_categories(category_code),
    FOREIGN KEY (severity_code) REFERENCES severity_levels(severity_code)
) ENGINE=InnoDB;

CREATE TABLE evidence_signals (
    signal_id INT PRIMARY KEY,
    incident_id INT NOT NULL,
    signal_type VARCHAR(50) NOT NULL,
    confidence_score DECIMAL(5,4),
    observed_at DATETIME(0) NOT NULL,
    CHECK (confidence_score BETWEEN 0 AND 1),
    FOREIGN KEY (incident_id) REFERENCES incidents(incident_id)
) ENGINE=InnoDB;

CREATE TABLE incident_reviews (
    review_id INT PRIMARY KEY,
    incident_id INT NOT NULL,
    reviewer_code VARCHAR(20) NOT NULL,
    policy_code VARCHAR(20),
    assessed_severity_code CHAR(2) NOT NULL,
    reviewed_at DATETIME(0) NOT NULL,
    finding VARCHAR(20) NOT NULL
        CHECK (finding IN (
            'Confirmed', 'Not Confirmed', 'Inconclusive'
        )),
    CHECK (finding <> 'Confirmed' OR policy_code IS NOT NULL),
    FOREIGN KEY (incident_id) REFERENCES incidents(incident_id),
    FOREIGN KEY (policy_code) REFERENCES policy_rules(policy_code),
    FOREIGN KEY (assessed_severity_code) REFERENCES severity_levels(severity_code)
) ENGINE=InnoDB;
