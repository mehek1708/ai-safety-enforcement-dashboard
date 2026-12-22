# *AI Safety Enforcement & Risk Analytics Dashboard*

An end-to-end AI governance and operational analytics project exploring how organizations can monitor AI safety incidents, evaluate policy enforcement, measure operational performance, and translate data into actionable program decisions.

Independently developed using Azure Database for MySQL, Python, SQL, and Power BI.

[Executive Case Study](docs/executive-case-study.md) |
[Architecture Overview](docs/architecture-overview.md) |
[Complete Student Build Guide](docs/student-build-guide.md)

> **Project Scope:** All incidents, users, policies, and enforcement outcomes are synthetic. This is an independent portfolio project, not a production system or a project affiliated with Microsoft.

## Project at a Glance

| Category | Details |
|---|---|
| Development | Independent, end-to-end |
| Domain | AI Safety, Responsible AI and Governance |
| Analysis Period | January–November 2026 |
| Simulated Incidents | 5,000 |
| Operational Records | 31,601 |
| Relational Tables | 10 |
| SQL Validation Checks Passed | 24 |
| Power BI Report Pages | 2 |
| DAX Measures | 10 |
| Project Focus | Technical Program Management, Solution Architecture and AI Governance |

## Problem Statement

As AI systems become more widely adopted, organizations need structured processes for identifying safety risks, reviewing incidents, enforcing policies, and evaluating the effectiveness of mitigation strategies.

Fragmented operational data can make it difficult to:

- Identify emerging safety risks.
- Prioritize high-severity incidents.
- Monitor response and resolution timelines.
- Evaluate enforcement consistency.
- Understand appeal outcomes.
- Track recurring safety incidents.
- Translate operational findings into program-level decisions.

This project simulates these challenges and demonstrates how a centralized analytics solution could support structured AI safety operations.

## My Role and Responsibilities

I independently designed, developed, validated, and documented the entire solution.

My responsibilities included:

- Project scoping and requirements definition
- AI safety incident taxonomy design
- Incident lifecycle and governance workflow modeling
- Cloud architecture and technology selection
- Synthetic data generation
- Relational database design
- SQL analytics and data validation
- Power BI semantic modeling and dashboard development
- Technical risk assessment and issue resolution
- Executive reporting and operational planning
- End-to-end technical documentation

## Project Objectives

- Establish a consistent incident management and reporting framework.
- Model human oversight throughout the enforcement lifecycle.
- Define measurable operational and governance indicators.
- Develop a secure and reproducible analytics pipeline.
- Identify simulated operational bottlenecks.
- Translate analytical findings into prioritized recommendations.

## Dashboard Overview

<table>
<tr>
<td width="60%" valign="top">
<a href="docs/screenshots/safety-operations-overview.png">
<img src="docs/screenshots/safety-operations-overview.png" width="100%" alt="AI Safety Operations Dashboard">
</a>
</td>
<td width="40%" valign="top">
<h3>1. Safety Operations Overview</h3>
<ul>
<li>Incident volume and trends</li>
<li>Risk category distribution</li>
<li>Severity classification</li>
<li>Response and resolution SLA compliance</li>
<li>Open incident backlog</li>
</ul>
</td>
</tr>
</table>

This dashboard supports operational visibility, risk prioritization, capacity planning, and identification of potential review bottlenecks.

<table>
<tr>
<td width="60%" valign="top">
<a href="docs/screenshots/enforcement-appeals.png">
<img src="docs/screenshots/enforcement-appeals.png" width="100%" alt="Enforcement and Appeals Dashboard">
</a>
</td>
<td width="40%" valign="top">
<h3>2. Enforcement and Appeals</h3>
<ul>
<li>Policy enforcement decisions</li>
<li>Enforcement action distribution</li>
<li>Appeal outcomes</li>
<li>Decision overturn rates</li>
<li>30-day incident recurrence</li>
</ul>
</td>
</tr>
</table>

This dashboard supports the evaluation of decision quality, human oversight, policy consistency, and follow-up outcomes.

Both Power BI report pages support interactive filtering and use a validated imported data snapshot.

## Simulated Incident Lifecycle

```mermaid
flowchart TD
    A[Incident Detection] --> B[Risk Classification]
    B --> C[Severity Assessment]
    C --> D[Human Review]
    D --> E{Escalation Required?}
    E -->|Yes| F[Escalated Review]
    E -->|No| G[Enforcement Decision]
    F --> G
    G --> H[Incident Resolution]
    G --> I{Appeal Submitted?}
    I -->|Yes| J[Independent Appeal Review]
    I -->|No| K[Eligible Follow-up]
    J --> K
    K --> L[Recurrence Analysis]
    H --> M[Operational Reporting]
    L --> M
```

The conceptual workflow incorporates risk-based prioritization, human review, escalation, enforcement, appeals, and subsequent outcome analysis.

## Solution Architecture

```mermaid
flowchart TD
    A[Python Synthetic Data Generator] --> B[CSV and SQL Seed Files]
    B --> C[(Azure MySQL Flexible Server)]
    C --> D[SQL Data Validation]
    D --> E[SQL Analytics Views]
    E --> F[Read-only TLS-protected Export]
    F --> G[CSV Snapshots]
    G --> H[Excel Workbook]
    H --> I[Power BI Semantic Model]
    I --> J[DAX Measures]
    J --> K[Safety Operations Dashboard]
    J --> L[Enforcement and Appeals Dashboard]
```

### Architecture Highlights

- Azure Database for MySQL Flexible Server 8.4
- 10 relational tables and 11 foreign-key constraints
- Separate incident-level and enforcement-level reporting views
- SQL common table expressions and window functions
- Least-privilege database access
- Server identity-verified TLS
- Restricted client firewall configuration
- Validated snapshot-based Power BI reporting

[View Detailed Architecture](docs/architecture-overview.md)

## Technology Stack

| Layer | Technology |
|---|---|
| Cloud Infrastructure | Microsoft Azure |
| Database | Azure Database for MySQL Flexible Server 8.4 |
| Data Generation | Python |
| Data Modeling and Transformation | SQL |
| Data Exchange | CSV, Microsoft Excel |
| Business Intelligence | Power BI |
| Analytical Measures | DAX |
| Version Control | Git, GitHub |
| Documentation | Markdown |

## Simulated Results

| Operational Metric | Result |
|---|---:|
| Detected Incidents | 5,000 |
| Resolved Incidents | 4,794 |
| Open Backlog | 206 |
| High/Critical Open Cases | 27 |
| Completed Response SLA Compliance | 78.06% |
| Completed Resolution SLA Compliance | 80.50% |
| Enforcement Decisions, Excluding No Action | 3,089 |
| Appeals Submitted | 425 |
| Resolved Appeals Overturned | 42 / 422 (9.95%) |
| Eligible 30-Day Recurrence | 247 / 2,572 (9.60%) |

These figures describe the synthetic dataset, not operational results achieved by a real organization.

## Operational Recommendations

| Priority | Proposed Action | Proposed Owner |
|---|---|---|
| P0 | Triage the 27 high/critical open incidents | Safety Operations |
| P1 | Investigate overdue responses and resolution bottlenecks | Operations and Engineering |
| P1 | Review overturned enforcement decisions and policy consistency | Policy and Quality Assurance |
| P2 | Analyze recurrence across comparable incident cohorts | Safety Analytics |

The proposed operating plan also establishes daily triage, weekly performance reviews, monthly governance reviews, and documented action ownership.

[Read the Executive Case Study](docs/executive-case-study.md)

## Architectural Decisions and Trade-offs

| Challenge | Decision | Trade-off |
|---|---|---|
| Azure SQL provisioning restrictions | Migrated to Azure MySQL | Required SQL dialect adaptation |
| Power BI connector difficulties | Implemented manual snapshot imports | Reduced reporting freshness |
| Database security requirements | Retained restricted network access and verified TLS | Additional connection configuration |
| Multiple reporting requirements | Separated incident and enforcement reporting views | Required careful relationship modeling |
| Data privacy | Generated fully synthetic records | Findings do not represent real-world behavior |
| Data integrity | Introduced SQL validation checks | Additional development and validation effort |

[Architecture Decision Record](docs/architecture-decision.md)

## Project Delivery and Program Management

The project was delivered through the following stages:

1. Project definition and success criteria
2. Incident taxonomy and lifecycle design
3. Relational data modeling
4. Synthetic data generation
5. Cloud infrastructure configuration
6. Technical issue resolution and architecture adaptation
7. SQL transformation and validation
8. Dashboard development
9. Executive analysis and operational recommendations
10. Technical documentation and knowledge transfer

## Data Quality and Validation

The solution passed 24 SQL validation checks:

- 10 record-count checks
- 14 lifecycle and governance integrity checks

Power BI measures were reconciled with the corresponding SQL analytics views.

Metric definitions distinguish completed SLA milestones from pending and overdue cases, resolved appeals from pending appeals, and eligible recurrence windows from incomplete observation periods.

## Security and Responsible AI Considerations

- Fully synthetic data
- Human decision rights and independent appeal review
- Least-privilege database permissions
- Encrypted database connections
- Server identity verification
- Restricted network access
- No database credentials stored in the repository
- Explicit metric definitions and limitations
- Separation of descriptive analysis from causal conclusions

## Repository Structure

```text
ai-safety-enforcement-dashboard/
├── data/
│   ├── synthetic/
│   └── powerbi/
├── docs/
│   ├── screenshots/
│   ├── project-charter.md
│   ├── incident-taxonomy.md
│   ├── incident-lifecycle.md
│   ├── data-model.md
│   ├── architecture-decision.md
│   ├── architecture-overview.md
│   ├── powerbi-model.md
│   ├── executive-case-study.md
│   └── student-build-guide.md
├── scripts/
│   └── generate_synthetic_data.py
├── sql/
│   └── mysql/
└── README.md
```

## Reproduce the Project

The project can be reproduced using Python 3 and an isolated MySQL 8.4 environment. Azure is optional for local reproduction.

1. Generate the synthetic dataset:

   ```bash
   python3 scripts/generate_synthetic_data.py
   ```

   The dataset uses the fixed seed `20261221`.

2. Create an empty database named `ai_safety_analytics` using `utf8mb4` and `utf8mb4_0900_ai_ci`.

3. Execute these schema scripts in order:

   - `sql/mysql/01_reference_schema.sql`
   - `sql/mysql/02_incident_schema.sql`
   - `sql/mysql/03_enforcement_schema.sql`

4. Execute `data/synthetic/seed.sql` once.

5. Run `sql/mysql/04_validate_data.sql` and confirm every check passes.

6. Create the reporting views:

   - `sql/mysql/05_incident_analytics.sql`
   - `sql/mysql/06_enforcement_analytics.sql`

7. Export the validated views using a restricted read-only account, or use the existing CSV snapshots under `data/powerbi/`.

8. Follow the Power BI model guide to configure the workbook, relationships, data types, and DAX measures.

Do not execute schema initialization or seed scripts against a populated database.

The original SQL Server drafts are retained for historical context. The implemented SQL dialect is MySQL.

## Project Documentation

| Document | Purpose |
|---|---|
| [Project Charter](docs/project-charter.md) | Scope, objectives, constraints and success criteria |
| [Incident Taxonomy](docs/incident-taxonomy.md) | Risk classification framework |
| [Incident Lifecycle](docs/incident-lifecycle.md) | Review, escalation and enforcement workflows |
| [Data Model](docs/data-model.md) | Relational database design |
| [Architecture Decision](docs/architecture-decision.md) | Technology migration and design rationale |
| [Architecture Overview](docs/architecture-overview.md) | Infrastructure, security and analytics pipeline |
| [Power BI Model Guide](docs/powerbi-model.md) | Reporting relationships and analytical measures |
| [Executive Case Study](docs/executive-case-study.md) | Findings and proposed operational decisions |
| [Student Build Guide](docs/student-build-guide.md) | Comprehensive implementation walkthrough, challenges and solutions |

## Limitations

- The simulation represents January–November 2026, with a cutoff of December 1, 2026, at 00:00 UTC.
- Incident volume trends were intentionally generated.
- Completed SLA rates exclude pending milestones, including overdue open cases.
- Appeal overturn rates are calculated using resolved appeals only.
- Recurrence rates use completed, eligible 30-day observation windows.
- Enforcement outcomes do not establish causal effectiveness.
- Dashboard refreshes rely on manual snapshot imports.
- No real customer or production data is used.

## Future Considerations

- Automated reporting pipelines
- Approved private network connectivity
- Scheduled and monitored data refresh
- Risk-based capacity planning
- Reviewer calibration analytics
- Additional governance and audit controls
- Production-grade monitoring and alerting

## Author

**Mahek Patel**

Independent Project Developer

Focus Areas: Technical Program Management, Solutions Architecture, AI Governance and Product Management.

[Portfolio](https://mehekp.com/) |
[GitHub](https://github.com/mehek1708)
