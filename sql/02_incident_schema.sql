CREATE TABLE dbo.incidents (
    incident_id INT PRIMARY KEY,
    synthetic_account_id INT NOT NULL,
    category_code CHAR(3) NOT NULL
        REFERENCES dbo.risk_categories(category_code),
    severity_code CHAR(2) NOT NULL
        REFERENCES dbo.severity_levels(severity_code),
    modality VARCHAR(20) NOT NULL
        CHECK (modality IN (
            'Text', 'Code', 'Image', 'Audio',
            'Video', 'Multimodal'
        )),
    detection_source VARCHAR(50) NOT NULL,
    detected_at DATETIME2(0) NOT NULL,
    first_response_at DATETIME2(0),
    resolved_at DATETIME2(0),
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
    )
);

CREATE TABLE dbo.evidence_signals (
    signal_id INT PRIMARY KEY,
    incident_id INT NOT NULL
        REFERENCES dbo.incidents(incident_id),
    signal_type VARCHAR(50) NOT NULL,
    confidence_score DECIMAL(5,4),
    observed_at DATETIME2(0) NOT NULL,
    CHECK (confidence_score BETWEEN 0 AND 1)
);

CREATE TABLE dbo.incident_reviews (
    review_id INT PRIMARY KEY,
    incident_id INT NOT NULL
        REFERENCES dbo.incidents(incident_id),
    reviewer_code VARCHAR(20) NOT NULL,
    policy_code VARCHAR(20)
        REFERENCES dbo.policy_rules(policy_code),
    assessed_severity_code CHAR(2) NOT NULL
        REFERENCES dbo.severity_levels(severity_code),
    reviewed_at DATETIME2(0) NOT NULL,
    finding VARCHAR(20) NOT NULL
        CHECK (finding IN (
            'Confirmed', 'Not Confirmed', 'Inconclusive'
        )),
    CHECK (finding <> 'Confirmed' OR policy_code IS NOT NULL)
);
