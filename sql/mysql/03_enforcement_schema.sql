USE ai_safety_analytics;

CREATE TABLE escalations (
    escalation_id INT PRIMARY KEY,
    incident_id INT NOT NULL,
    target_team VARCHAR(50) NOT NULL,
    escalation_reason VARCHAR(100) NOT NULL,
    escalated_at DATETIME(0) NOT NULL,
    acknowledged_at DATETIME(0),
    CHECK (acknowledged_at >= escalated_at),
    FOREIGN KEY (incident_id) REFERENCES incidents(incident_id)
) ENGINE=InnoDB;

CREATE TABLE enforcement_actions (
    action_id INT PRIMARY KEY,
    review_id INT NOT NULL,
    action_type VARCHAR(30) NOT NULL
        CHECK (action_type IN (
            'Warning', 'Temporary Restriction',
            'Account Suspension', 'Content Block',
            'No Action'
        )),
    decided_at DATETIME(0) NOT NULL,
    applied_at DATETIME(0),
    action_status VARCHAR(20) NOT NULL
        CHECK (action_status IN (
            'Pending', 'Applied', 'Reversed',
            'Not Applicable'
        )),
    CHECK (applied_at >= decided_at),
    FOREIGN KEY (review_id) REFERENCES incident_reviews(review_id)
) ENGINE=InnoDB;

CREATE TABLE appeals (
    appeal_id INT PRIMARY KEY,
    action_id INT NOT NULL,
    reviewer_code VARCHAR(20),
    submitted_at DATETIME(0) NOT NULL,
    resolved_at DATETIME(0),
    outcome VARCHAR(20) NOT NULL
        CHECK (outcome IN (
            'Pending', 'Upheld', 'Modified', 'Overturned'
        )),
    CHECK (resolved_at >= submitted_at),
    CHECK (
        (outcome = 'Pending' AND resolved_at IS NULL)
        OR
        (outcome <> 'Pending'
            AND resolved_at IS NOT NULL
            AND reviewer_code IS NOT NULL)
    ),
    FOREIGN KEY (action_id) REFERENCES enforcement_actions(action_id)
) ENGINE=InnoDB;

CREATE TABLE mitigation_evaluations (
    evaluation_id INT PRIMARY KEY,
    action_id INT NOT NULL,
    evaluated_at DATETIME(0) NOT NULL,
    observation_days INT NOT NULL
        CHECK (observation_days > 0),
    recurrence_count INT NOT NULL
        CHECK (recurrence_count >= 0),
    UNIQUE (action_id, observation_days),
    FOREIGN KEY (action_id) REFERENCES enforcement_actions(action_id)
) ENGINE=InnoDB;
