-- SYNTHETIC PORTFOLIO PROJECT | Enforcement-decision grain
-- One row per decision, including No Action. Exclude No Action from enforcement rates.
-- Recurrence is descriptive; incomplete windows and reversed actions are excluded.
USE ai_safety_analytics;

CREATE OR REPLACE SQL SECURITY INVOKER VIEW vw_enforcement_snapshot AS
WITH ranked_appeals AS (
    SELECT p.*,
           ROW_NUMBER() OVER (PARTITION BY action_id ORDER BY submitted_at DESC, appeal_id DESC) AS appeal_rank,
           COUNT(*) OVER (PARTITION BY action_id) AS appeal_count,
           SUM(CASE WHEN outcome <> 'Pending' THEN 1 ELSE 0 END) OVER (PARTITION BY action_id) AS resolved_appeal_count,
           SUM(CASE WHEN outcome = 'Overturned' THEN 1 ELSE 0 END) OVER (PARTITION BY action_id) AS overturned_appeal_count
    FROM appeals p
),
decision_base AS (
    SELECT a.action_id, r.incident_id, a.review_id,
           i.synthetic_account_id, i.category_code, c.category_name,
           i.severity_code AS initial_severity_code,
           r.assessed_severity_code, s.severity_name AS assessed_severity_name,
           s.severity_rank AS assessed_severity_rank,
           i.modality, i.detection_source, i.detected_at,
           r.policy_code, r.finding AS review_finding, r.reviewed_at,
           a.action_type, a.action_status, a.decided_at, a.applied_at,
           DATE(a.decided_at) AS decision_date,
           CAST(DATE_FORMAT(a.decided_at, '%Y-%m-01') AS DATE) AS decision_month,
           CAST('2026-12-01 00:00:00' AS DATETIME) AS snapshot_utc,
           1 AS is_synthetic,
           ROUND(TIMESTAMPDIFF(SECOND, r.reviewed_at, a.decided_at) / 60.0, 2) AS decision_latency_minutes,
           ROUND(TIMESTAMPDIFF(SECOND, a.decided_at, a.applied_at) / 60.0, 2) AS application_latency_minutes,
           COALESCE(p.appeal_count, 0) AS appeal_count,
           COALESCE(p.resolved_appeal_count, 0) AS resolved_appeal_count,
           COALESCE(p.overturned_appeal_count, 0) AS overturned_appeal_count,
           p.appeal_id AS latest_appeal_id,
           p.submitted_at AS latest_appeal_submitted_at,
           p.resolved_at AS latest_appeal_resolved_at,
           COALESCE(p.outcome, 'Not Appealed') AS latest_appeal_outcome,
           ROUND(TIMESTAMPDIFF(SECOND, p.submitted_at, p.resolved_at) / 3600.0, 2) AS latest_appeal_turnaround_hours,
           CASE WHEN p.resolved_at IS NOT NULL
                THEN CASE WHEN p.reviewer_code <> r.reviewer_code THEN 1 ELSE 0 END
           END AS latest_appeal_independent_review_flag,
           m.evaluation_id AS mitigation_evaluation_id,
           m.evaluated_at AS mitigation_evaluated_at,
           m.observation_days,
           m.recurrence_count
    FROM enforcement_actions a
    JOIN incident_reviews r ON a.review_id = r.review_id
    JOIN incidents i ON r.incident_id = i.incident_id
    JOIN risk_categories c ON i.category_code = c.category_code
    JOIN severity_levels s ON r.assessed_severity_code = s.severity_code
    LEFT JOIN ranked_appeals p ON a.action_id = p.action_id AND p.appeal_rank = 1
    LEFT JOIN mitigation_evaluations m ON a.action_id = m.action_id AND m.observation_days = 30
)
SELECT b.*,
       CASE WHEN action_type <> 'No Action' THEN 1 ELSE 0 END AS enforcement_flag,
       CASE WHEN action_status IN ('Applied','Reversed') THEN 1 ELSE 0 END AS ever_applied_flag,
       CASE WHEN appeal_count > 0 THEN 1 ELSE 0 END AS appealed_action_flag,
       CASE WHEN action_status = 'Reversed' THEN 1 ELSE 0 END AS reversed_action_flag,
       CASE
           WHEN action_type = 'No Action' THEN 'Not applicable'
           WHEN action_status = 'Reversed' THEN 'Excluded - reversed'
           WHEN action_status = 'Pending' THEN 'Pending application'
           WHEN DATE_ADD(applied_at, INTERVAL 30 DAY) >= snapshot_utc THEN 'Incomplete 30-day window'
           WHEN mitigation_evaluation_id IS NOT NULL THEN 'Evaluated'
           ELSE 'Missing evaluation'
       END AS mitigation_followup_status,
       CASE WHEN mitigation_evaluation_id IS NOT NULL THEN 1 ELSE 0 END AS evaluated_action_flag,
       CASE WHEN mitigation_evaluation_id IS NOT NULL
            THEN CASE WHEN recurrence_count > 0 THEN 1 ELSE 0 END
       END AS recurrence_flag
FROM decision_base b;

-- Grain and reconciliation checks; no fan-out from appeals or evaluations.
SELECT COUNT(*) AS decision_rows, COUNT(DISTINCT action_id) AS distinct_decisions,
       SUM(enforcement_flag) AS actual_enforcement_decisions,
       SUM(ever_applied_flag) AS ever_applied_actions,
       SUM(appeal_count) AS total_appeals,
       SUM(resolved_appeal_count) AS resolved_appeals,
       SUM(overturned_appeal_count) AS overturned_appeals,
       SUM(evaluated_action_flag) AS evaluated_actions
FROM vw_enforcement_snapshot;

-- Compare four actual enforcement types; denominators are explicitly displayed.
SELECT action_type,
       COUNT(*) AS enforcement_decisions,
       SUM(ever_applied_flag) AS ever_applied,
       SUM(appealed_action_flag) AS appealed_actions,
       ROUND(100.0 * SUM(appealed_action_flag) / NULLIF(SUM(ever_applied_flag), 0), 2) AS appealed_action_pct,
       SUM(resolved_appeal_count) AS resolved_appeals,
       SUM(overturned_appeal_count) AS overturned_appeals,
       ROUND(100.0 * SUM(overturned_appeal_count) / NULLIF(SUM(resolved_appeal_count), 0), 2) AS overturn_pct,
       SUM(evaluated_action_flag) AS evaluated_30d,
       SUM(COALESCE(recurrence_flag, 0)) AS actions_with_recurrence,
       ROUND(100.0 * SUM(COALESCE(recurrence_flag, 0)) /
             NULLIF(SUM(evaluated_action_flag),0), 2) AS recurrence_30d_pct
FROM vw_enforcement_snapshot
WHERE enforcement_flag = 1
GROUP BY action_type
ORDER BY enforcement_decisions DESC, action_type;
