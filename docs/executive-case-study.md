# Executive case study: AI safety enforcement and risk analytics

**Role:** Independent portfolio project; technical program management and analytics simulation  
**Dataset:** Fictional AI safety operations, January–November 2026  
**Decision audience (simulated):** Safety operations, policy, engineering, and quality assurance leads

## Situation and objective

A safety operations team needs one consistent view of detection, risk severity, human review, escalation, enforcement, appeal outcomes and recurrence. The objective was to translate these lifecycle events into auditable operational indicators and concrete program decisions without handling real customer data.

The solution defines a relational lifecycle, generates a reproducible synthetic dataset, validates data integrity, transforms the database into two reporting views, and presents the results in Power BI. When Azure SQL provisioning was restricted and the direct Power BI MySQL connector failed, the implementation adapted to Azure MySQL and secure manual snapshots rather than relaxing network security.

## What the simulation shows

| Simulated signal | Evidence | Interpretation |
|---|---|---|
| Rising incident workload | 296 incidents in January; 546 in October; 899 in November (+64.7% vs October) | Deliberately simulated volume surge gives an opportunity to test capacity planning. |
| Risk concentration | Fraud/deception 946 of 5,000 (18.92%); harmful content 872 (17.44%) | Highest-volume categories warrant triage and review calibration. Volume alone is not a severity measure. |
| Open case exposure | 206 open cases (4.12%); 22 high and 5 critical cases | Prioritize the 27 initially high/critical cases instead of optimizing backlog volume alone. |
| Completed response SLA | 3,874 met / 4,963 completed (78.06%); 17 additional open overdue responses | Inspect queue delay and escalation handling. Do not count open cases as completed misses or successes. |
| Completed resolution SLA | 3,859 met / 4,794 completed (80.50%); 30 additional open overdue resolutions | Investigate resolution bottlenecks and differences in case complexity. |
| Appeal quality signal | 42 overturned / 422 resolved (9.95%); 3 pending | Review decision quality; overturns are not a direct estimate of all erroneous actions. |
| Follow-up outcomes | 247 / 2,572 evaluated actions had recurrence (9.60%) | Compare comparable cohorts; incomplete windows and excluded actions are not in the denominator. |

### Enforcement decision detail

| Action | Decisions | Resolved appeals | Overturned | Overturn rate | Evaluated at 30d | Recurred | Recurrence |
|---|---:|---:|---:|---:|---:|---:|---:|
| Content Block | 1,011 | 117 | 12 | 10.26% | 838 | 91 | 10.86% |
| Warning | 893 | 55 | 7 | 12.73% | 775 | 72 | 9.29% |
| Temporary Restriction | 879 | 176 | 20 | 11.36% | 710 | 54 | 7.61% |
| Account Suspension | 306 | 74 | 3 | 4.05% | 249 | 30 | 12.05% |
| **Total** | **3,089** | **422** | **42** | **9.95%** | **2,572** | **247** | **9.60%** |

Of 4,845 total decision records, 1,756 were No Action. Of the 3,089 actual enforcement decisions, 3,087 were ever applied (including reversed actions). Follow-up excludes 473 incomplete windows, 42 reversed actions, and 2 pending applications. The recurrence outcome represents a subsequent confirmed incident involving the same fictional account and category within the observation window.

Differences reflect simulated selection and scenario assumptions, not a causal ranking of interventions.

## Proposed operating plan

The following assignments and targets are illustrative planning choices, not real organizational commitments or achieved improvements.

| Priority | Proposed owner | Action | Timing | Proposed completion criteria |
|---|---|---|---|---|
| P0 | Safety operations lead | Triage all 27 high/critical backlog cases; check overdue milestones and assign accountable reviewers. | First 24 hours | Every high/critical case has an owner and documented next action. |
| P1 | Operations + engineering | Inspect queue and escalation delays; focus on peak-volume periods and high-volume categories. | First week | Baseline the 17 overdue responses and 30 overdue resolutions separately; define capacity options and an SLA recovery target. |
| P1 | Policy + review QA | Sample warning and temporary-restriction appeal outcomes; compare review evidence, policy interpretation, and reviewer calibration. | First two weeks | Publish a reason-coded review of overturned decisions, with agreed corrective actions; retain independent appeal review. |
| P2 | Safety analytics | Analyze recurrence by assessed severity, risk category and eligible action cohorts; report cohort sizes and missing/incomplete windows. | Within 30 days | Report descriptive, stratified rates without causal claims; propose an evaluation design with policy and governance approval. |

### Cadence and risk management

- Daily simulated case triage: review high/critical backlog and open overdue milestones.
- Weekly operational review: incident trends, completed SLA rates, open overdue measures, action distribution and decision quality.
- Monthly governance review: appeal independence, overturn reasons, follow-up eligibility and recurrence.
- Maintain an action log with owners, due dates, and evidence of closure.
- Maintain human decision rights and use role-restricted reporting; avoid optimizing enforcement volume or overturn rate as isolated targets.

## Trade-offs and lessons

The direct cloud connector was not successfully established. The manually imported snapshot preserves a restricted database firewall and avoids a paid gateway, but introduces freshness and manual handling risks. In a production design, reassess approved private networking, automated service identities and refresh, monitoring, privacy controls, validated SLA objectives and maintenance procedures.

The strongest portfolio lesson is the linkage between engineering validation and program decisions: the dashboard separates incident and decision grains, distinguishes completed SLA performance from outstanding work, and makes the denominators and limitations behind enforcement quality and mitigation outcomes visible.
