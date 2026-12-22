CREATE TABLE dbo.escalations (
    escalation_id INT PRIMARY KEY,
    incident_id INT NOT NULL
        REFERENCES dbo.incidents(incident_id),
    target_team VARCHAR(50) NOT NULL,
    escalation_reason VARCHAR(100) NOT NULL,
    escalated_at DATETIME2(0) NOT NULL,
    acknowledged_at DATETIME2(0),
    CHECK (acknowledged_at >= escalated_at)
);

CREATE TABLE dbo.enforcement_actions (
    action_id INT PRIMARY KEY,
    review_id INT NOT NULL
        REFERENCES dbo.incident_reviews(review_id),
    action_type VARCHAR(30) NOT NULL
        CHECK (action_type IN (
            'Warning', 'Temporary Restriction',
            'Account Suspension', 'Content Block',
            'No Action'
        )),
    decided_at DATETIME2(0) NOT NULL,
    applied_at DATETIME2(0),
    action_status VARCHAR(20) NOT NULL
        CHECK (action_status IN (
            'Pending', 'Applied', 'Reversed',
            'Not Applicable'
        )),
    CHECK (applied_at >= decided_at)
);

CREATE TABLE dbo.appeals (
    appeal_id INT PRIMARY KEY,
    action_id INT NOT NULL
        REFERENCES dbo.enforcement_actions(action_id),
    reviewer_code VARCHAR(20),
    submitted_at DATETIME2(0) NOT NULL,
    resolved_at DATETIME2(0),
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
    )
);

CREATE TABLE dbo.mitigation_evaluations (
    evaluation_id INT PRIMARY KEY,
    action_id INT NOT NULL
        REFERENCES dbo.enforcement_actions(action_id),
    evaluated_at DATETIME2(0) NOT NULL,
    observation_days INT NOT NULL
        CHECK (observation_days > 0),
    recurrence_count INT NOT NULL
        CHECK (recurrence_count >= 0),
    UNIQUE (action_id, observation_days)
);
