# Relational Data Model

| Table | Purpose |
|---|---|
| risk_categories | AI misuse taxonomy |
| severity_levels | Risk severity and SLA thresholds |
| policy_rules | Simulated safety policies |
| incidents | Central incident records |
| evidence_signals | Synthetic detection metadata |
| incident_reviews | Human investigation outcomes |
| escalations | Escalation history |
| enforcement_actions | Enforcement decisions |
| appeals | Enforcement appeals and outcomes |
| mitigation_evaluations | Follow-up effectiveness assessments |

## Design Principles
- One incident can have multiple evidence signals and reviews.
- Escalations and enforcement actions have independent records.
- Appeals reference enforcement actions.
- Severity levels define SLA thresholds.
- Evidence contains synthetic metadata, not real harmful content.
- Primary and foreign keys enforce relational integrity.
- All timestamps are stored in UTC.
