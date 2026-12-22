-- SYNTHETIC PORTFOLIO PROJECT | Incident-grain analytics layer
-- Snapshot as of 2026-12-01 00:00:00 UTC, matching data/synthetic/metadata.json.
-- Initial severity drives simulated SLA targets; review severity is tracked separately.
-- Aggregate each one-to-many relationship BEFORE joining to incidents.
USE ai_safety_analytics;

CREATE OR REPLACE SQL SECURITY INVOKER VIEW vw_incident_snapshot AS
WITH
snapshot_parameters AS (
    SELECT CAST('2026-12-01 00:00:00' AS DATETIME) AS snapshot_utc
),
ranked_reviews AS (
    SELECT r.*,
           ROW_NUMBER() OVER (
               PARTITION BY incident_id ORDER BY reviewed_at DESC, review_id DESC
           ) AS review_rank,
           COUNT(*) OVER (PARTITION BY incident_id) AS review_count
    FROM incident_reviews r
),
evidence_rollup AS (
    SELECT incident_id, COUNT(*) AS evidence_signal_count
    FROM evidence_signals
    GROUP BY incident_id
),
escalation_rollup AS (
    SELECT incident_id, COUNT(*) AS escalation_count,
           MIN(escalated_at) AS first_escalated_at,
           COUNT(acknowledged_at) AS acknowledged_escalation_count
    FROM escalations
    GROUP BY incident_id
),
action_rollup AS (
    SELECT r.incident_id, COUNT(*) AS decision_count,
           SUM(CASE WHEN a.action_type <> 'No Action' THEN 1 ELSE 0 END) AS enforcement_action_count,
           SUM(CASE WHEN a.action_status IN ('Applied','Reversed') THEN 1 ELSE 0 END) AS ever_applied_count,
           SUM(CASE WHEN a.action_status = 'Pending' THEN 1 ELSE 0 END) AS pending_action_count,
           SUM(CASE WHEN a.action_status = 'Reversed' THEN 1 ELSE 0 END) AS reversed_action_count
    FROM enforcement_actions a
    JOIN incident_reviews r ON a.review_id = r.review_id
    GROUP BY r.incident_id
),
appeal_rollup AS (
    SELECT r.incident_id, COUNT(*) AS appeal_count,
           SUM(CASE WHEN p.outcome <> 'Pending' THEN 1 ELSE 0 END) AS resolved_appeal_count,
           SUM(CASE WHEN p.outcome = 'Overturned' THEN 1 ELSE 0 END) AS overturned_appeal_count
    FROM appeals p
    JOIN enforcement_actions a ON p.action_id = a.action_id
    JOIN incident_reviews r ON a.review_id = r.review_id
    GROUP BY r.incident_id
),
incident_base AS (
    SELECT i.incident_id, i.synthetic_account_id, i.category_code, c.category_name,
           i.severity_code, s.severity_name, s.severity_rank,
           i.modality, i.detection_source, i.status AS incident_status,
           i.detected_at, i.first_response_at, i.resolved_at,
           DATE(i.detected_at) AS detected_date,
           CAST(DATE_FORMAT(i.detected_at, '%Y-%m-01') AS DATE) AS detected_month,
           p.snapshot_utc, 1 AS is_synthetic,
           s.response_sla_minutes, s.resolution_sla_minutes,
           TIMESTAMPDIFF(SECOND, i.detected_at, i.first_response_at) AS response_seconds,
           TIMESTAMPDIFF(SECOND, i.detected_at, i.resolved_at) AS resolution_seconds,
           TIMESTAMPDIFF(SECOND, i.detected_at, p.snapshot_utc) AS age_seconds,
           r.review_id AS latest_review_id,
           r.reviewed_at AS latest_reviewed_at,
           COALESCE(r.finding, 'Not Reviewed') AS latest_review_finding,
           r.assessed_severity_code AS latest_assessed_severity_code,
           r.policy_code AS latest_policy_code,
           COALESCE(r.review_count, 0) AS review_count,
           COALESCE(e.evidence_signal_count, 0) AS evidence_signal_count,
           COALESCE(x.escalation_count, 0) AS escalation_count,
           x.first_escalated_at,
           COALESCE(x.acknowledged_escalation_count, 0) AS acknowledged_escalation_count,
           COALESCE(a.decision_count, 0) AS decision_count,
           COALESCE(a.enforcement_action_count, 0) AS enforcement_action_count,
           COALESCE(a.ever_applied_count, 0) AS ever_applied_count,
           COALESCE(a.pending_action_count, 0) AS pending_action_count,
           COALESCE(a.reversed_action_count, 0) AS reversed_action_count,
           COALESCE(q.appeal_count, 0) AS appeal_count,
           COALESCE(q.resolved_appeal_count, 0) AS resolved_appeal_count,
           COALESCE(q.overturned_appeal_count, 0) AS overturned_appeal_count
    FROM incidents i
    JOIN risk_categories c ON i.category_code = c.category_code
    JOIN severity_levels s ON i.severity_code = s.severity_code
    CROSS JOIN snapshot_parameters p
    LEFT JOIN ranked_reviews r ON i.incident_id = r.incident_id AND r.review_rank = 1
    LEFT JOIN evidence_rollup e ON i.incident_id = e.incident_id
    LEFT JOIN escalation_rollup x ON i.incident_id = x.incident_id
    LEFT JOIN action_rollup a ON i.incident_id = a.incident_id
    LEFT JOIN appeal_rollup q ON i.incident_id = q.incident_id
    WHERE i.detected_at < p.snapshot_utc
)
SELECT b.*,
       ROUND(response_seconds / 60.0, 2) AS response_minutes,
       ROUND(resolution_seconds / 60.0, 2) AS resolution_minutes,
       CASE WHEN incident_status <> 'Resolved' THEN ROUND(age_seconds / 3600.0, 2) END AS backlog_age_hours,
       CASE
           WHEN response_seconds <= response_sla_minutes * 60 THEN 'Met'
           WHEN response_seconds IS NOT NULL THEN 'Breached'
           WHEN age_seconds > response_sla_minutes * 60 THEN 'Open overdue'
           ELSE 'Open within SLA'
       END AS response_sla_state,
       CASE
           WHEN resolution_seconds <= resolution_sla_minutes * 60 THEN 'Met'
           WHEN resolution_seconds IS NOT NULL THEN 'Breached'
           WHEN age_seconds > resolution_sla_minutes * 60 THEN 'Open overdue'
           ELSE 'Open within SLA'
       END AS resolution_sla_state,
       CASE WHEN severity_rank >= 3 AND incident_status <> 'Resolved' THEN 1 ELSE 0 END AS high_risk_backlog_flag,
       CASE WHEN latest_review_finding = 'Confirmed' THEN 1 ELSE 0 END AS confirmed_violation_flag,
       CASE WHEN escalation_count > 0 THEN 1 ELSE 0 END AS escalated_incident_flag
FROM incident_base b;

-- Grain check: exactly one row per incident, with a reconciled backlog count.
SELECT COUNT(*) AS view_rows,
       COUNT(DISTINCT incident_id) AS distinct_incidents,
       SUM(CASE WHEN incident_status = 'Resolved' THEN 1 ELSE 0 END) AS resolved_incidents,
       SUM(CASE WHEN incident_status <> 'Resolved' THEN 1 ELSE 0 END) AS open_backlog,
       SUM(high_risk_backlog_flag) AS high_risk_backlog
FROM vw_incident_snapshot;

-- SLA numerator/denominator definitions:
-- Completed compliance = met / (met + breached).
-- Pending cases are reported separately and never silently counted as met.
SELECT 'Initial response' AS sla,
       SUM(response_sla_state = 'Met') AS met,
       SUM(response_sla_state = 'Breached') AS breached,
       SUM(response_sla_state = 'Open overdue') AS open_overdue,
       SUM(response_sla_state = 'Open within SLA') AS open_within_sla,
       ROUND(100.0 * SUM(response_sla_state = 'Met') /
             NULLIF(SUM(response_sla_state IN ('Met','Breached')),0),2) AS completed_compliance_pct
FROM vw_incident_snapshot
UNION ALL
SELECT 'Resolution',
       SUM(resolution_sla_state = 'Met'), SUM(resolution_sla_state = 'Breached'),
       SUM(resolution_sla_state = 'Open overdue'), SUM(resolution_sla_state = 'Open within SLA'),
       ROUND(100.0 * SUM(resolution_sla_state = 'Met') /
             NULLIF(SUM(resolution_sla_state IN ('Met','Breached')),0),2)
FROM vw_incident_snapshot;
