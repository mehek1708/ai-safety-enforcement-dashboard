-- Independent portfolio simulation: QA checks for the fixed synthetic dataset.
-- Read-only; run after seed.sql. Every check should pass.
USE ai_safety_analytics;

-- Reconcile all loaded tables against the generation manifest and reference seeds.
WITH row_counts AS (
    SELECT 'risk_categories' AS table_name, 8 AS expected_rows, COUNT(*) AS actual_rows FROM risk_categories
    UNION ALL SELECT 'severity_levels', 4, COUNT(*) FROM severity_levels
    UNION ALL SELECT 'policy_rules', 8, COUNT(*) FROM policy_rules
    UNION ALL SELECT 'incidents', 5000, COUNT(*) FROM incidents
    UNION ALL SELECT 'evidence_signals', 10705, COUNT(*) FROM evidence_signals
    UNION ALL SELECT 'incident_reviews', 5830, COUNT(*) FROM incident_reviews
    UNION ALL SELECT 'escalations', 2224, COUNT(*) FROM escalations
    UNION ALL SELECT 'enforcement_actions', 4845, COUNT(*) FROM enforcement_actions
    UNION ALL SELECT 'appeals', 425, COUNT(*) FROM appeals
    UNION ALL SELECT 'mitigation_evaluations', 2572, COUNT(*) FROM mitigation_evaluations
)
SELECT table_name, expected_rows, actual_rows,
       CASE WHEN expected_rows = actual_rows THEN 'PASS' ELSE 'FAIL' END AS result
FROM row_counts;

-- Cross-table governance and lifecycle checks.
WITH checks AS (
    SELECT '01 Incident lifecycle and cutoff' AS check_name, COUNT(*) AS violations
    FROM incidents
    WHERE detected_at < '2026-01-01' OR detected_at >= '2026-12-01'
       OR first_response_at < detected_at OR first_response_at >= '2026-12-01'
       OR resolved_at < first_response_at OR resolved_at >= '2026-12-01'
       OR (status = 'Open' AND (first_response_at IS NOT NULL OR resolved_at IS NOT NULL))
       OR (status = 'In Review' AND (first_response_at IS NULL OR resolved_at IS NOT NULL))
       OR (status = 'Resolved' AND (first_response_at IS NULL OR resolved_at IS NULL))

    UNION ALL
    SELECT '02 Evidence chronology', COUNT(*)
    FROM evidence_signals s JOIN incidents i USING (incident_id)
    WHERE s.observed_at < i.detected_at OR s.observed_at >= '2026-12-01'
       OR s.observed_at > i.resolved_at

    UNION ALL
    SELECT '03 Incident missing detection evidence', COUNT(*)
    FROM incidents i
    WHERE NOT EXISTS (SELECT 1 FROM evidence_signals s WHERE s.incident_id = i.incident_id)

    UNION ALL
    SELECT '04 Human review chronology', COUNT(*)
    FROM incident_reviews r JOIN incidents i USING (incident_id)
    WHERE i.first_response_at IS NULL OR r.reviewed_at < i.first_response_at
       OR r.reviewed_at >= '2026-12-01' OR r.reviewed_at > i.resolved_at

    UNION ALL
    SELECT '05 Confirmed policy matches category', COUNT(*)
    FROM incident_reviews r JOIN incidents i USING (incident_id)
    LEFT JOIN policy_rules p ON p.policy_code = r.policy_code
    WHERE (r.finding = 'Confirmed' AND
          (p.policy_code IS NULL OR p.category_code <> i.category_code))
       OR (r.finding <> 'Confirmed' AND r.policy_code IS NOT NULL)

    UNION ALL
    SELECT '06 Escalation chronology', COUNT(*)
    FROM escalations e JOIN incidents i USING (incident_id)
    WHERE e.escalated_at < i.detected_at OR e.escalated_at > i.resolved_at
       OR e.escalated_at >= '2026-12-01'
       OR e.acknowledged_at < e.escalated_at OR e.acknowledged_at >= '2026-12-01'

    UNION ALL
    SELECT '07 Enforcement evidence and chronology', COUNT(*)
    FROM enforcement_actions a JOIN incident_reviews r USING (review_id)
    JOIN incidents i USING (incident_id)
    WHERE (a.action_type <> 'No Action' AND r.finding <> 'Confirmed')
       OR a.decided_at < r.reviewed_at OR a.decided_at >= '2026-12-01'
       OR a.applied_at < a.decided_at OR a.applied_at >= '2026-12-01'
       OR a.decided_at > i.resolved_at OR a.applied_at > i.resolved_at
       OR (a.action_type = 'No Action' AND a.action_status <> 'Not Applicable')
       OR (a.action_type <> 'No Action' AND a.action_status = 'Not Applicable')
       OR (a.action_status IN ('Applied','Reversed') AND a.applied_at IS NULL)
       OR (a.action_status IN ('Pending','Not Applicable') AND a.applied_at IS NOT NULL)

    UNION ALL
    SELECT '08 Enforcement uses final review', COUNT(*)
    FROM enforcement_actions a JOIN incident_reviews r USING (review_id)
    WHERE EXISTS (
        SELECT 1 FROM incident_reviews later
        WHERE later.incident_id = r.incident_id AND later.reviewed_at > r.reviewed_at
    )

    UNION ALL
    SELECT '09 Resolved incident missing disposition', COUNT(*)
    FROM incidents i
    WHERE i.status = 'Resolved' AND NOT EXISTS (
        SELECT 1 FROM incident_reviews r JOIN enforcement_actions a USING (review_id)
        WHERE r.incident_id = i.incident_id
          AND a.action_status IN ('Applied', 'Reversed', 'Not Applicable')
    )

    UNION ALL
    SELECT '10 Independent appeal review', COUNT(*)
    FROM appeals p JOIN enforcement_actions a USING (action_id)
    JOIN incident_reviews r USING (review_id)
    WHERE a.applied_at IS NULL OR p.submitted_at < a.applied_at
       OR p.submitted_at >= '2026-12-01' OR p.resolved_at >= '2026-12-01'
       OR p.resolved_at < p.submitted_at
       OR (p.outcome = 'Pending' AND p.resolved_at IS NOT NULL)
       OR (p.outcome <> 'Pending' AND
           (p.resolved_at IS NULL OR p.reviewer_code IS NULL OR p.reviewer_code = r.reviewer_code))

    UNION ALL
    SELECT '11 Reversals reconcile to overturned appeals', COUNT(*)
    FROM enforcement_actions a
    WHERE (a.action_status = 'Reversed' AND NOT EXISTS (
              SELECT 1 FROM appeals p WHERE p.action_id = a.action_id AND p.outcome = 'Overturned'))
       OR (a.action_status <> 'Reversed' AND EXISTS (
              SELECT 1 FROM appeals p WHERE p.action_id = a.action_id AND p.outcome = 'Overturned'))

    UNION ALL
    SELECT '12 Complete mitigation windows', COUNT(*)
    FROM mitigation_evaluations m JOIN enforcement_actions a USING (action_id)
    WHERE a.action_status <> 'Applied' OR a.applied_at IS NULL
       OR m.observation_days <> 30
       OR m.evaluated_at <> DATE_ADD(a.applied_at, INTERVAL 30 DAY)
       OR m.evaluated_at >= '2026-12-01'

    UNION ALL
    SELECT '13 Recurrence reconciles to confirmed incidents', COUNT(*)
    FROM mitigation_evaluations m JOIN enforcement_actions a USING (action_id)
    JOIN incident_reviews r USING (review_id)
    JOIN incidents original ON original.incident_id = r.incident_id
    WHERE m.recurrence_count <> (
        SELECT COUNT(DISTINCT later.incident_id)
        FROM incidents later JOIN incident_reviews lr ON lr.incident_id = later.incident_id
        WHERE later.synthetic_account_id = original.synthetic_account_id
          AND later.category_code = original.category_code
          AND later.incident_id <> original.incident_id
          AND later.detected_at > a.applied_at
          AND later.detected_at <= m.evaluated_at
          AND lr.finding = 'Confirmed'
          AND lr.reviewed_at <= m.evaluated_at
    )

    UNION ALL
    SELECT '14 All eligible actions have follow-up', COUNT(*)
    FROM enforcement_actions a
    WHERE a.action_status = 'Applied'
      AND DATE_ADD(a.applied_at, INTERVAL 30 DAY) < '2026-12-01'
      AND NOT EXISTS (SELECT 1 FROM mitigation_evaluations m WHERE m.action_id = a.action_id)
)
SELECT check_name, violations,
       CASE WHEN violations = 0 THEN 'PASS' ELSE 'FAIL' END AS result
FROM checks
ORDER BY check_name;
