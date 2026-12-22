# AI Safety Enforcement & Risk Analytics Dashboard

An independent, end-to-end analytics portfolio project demonstrating AI safety operations, risk triage, policy enforcement, human oversight, and program-level decision support.

**Scope:** January–November 2026 (simulation cutoff: December 1, 2026, 00:00 UTC). All records, users, policies, review outcomes, and SLA thresholds are fictional. This project is not affiliated with Microsoft and does not operate on real users.

## Dashboard

### Safety operations overview

![Power BI report showing incident volume, SLA compliance, category distribution, and backlog severity](docs/screenshots/safety-operations-overview.png)

### Enforcement and appeals

![Power BI report showing enforcement decisions, appeal overturn rates, and 30-day recurrence](docs/screenshots/enforcement-appeals.png)

The two Power BI report pages support interactive filtering. The underlying measures were reconciled against the SQL analytics views; the report uses a validated imported snapshot rather than a live database connection.

## Results from the simulated dataset

| Metric | Result |
|---|---:|
| Detected incidents | 5,000 |
| Resolved incidents | 4,794 |
| Open backlog | 206 |
| High/critical open backlog | 27 |
| Initial response SLA compliance (completed responses) | 78.06% |
| Resolution SLA compliance (completed resolutions) | 80.50% |
| Actual enforcement decisions (excluding No Action) | 3,089 |
| Appeals submitted | 425 |
| Resolved appeals overturned | 42 / 422 (9.95%) |
| Evaluated actions with 30-day recurrence | 247 / 2,572 (9.60%) |

The observed patterns are properties of the simulation. The recommendations in the [executive case study](docs/executive-case-study.md) illustrate how an operations team might prioritize work, not actual outcomes achieved by a company.

## Architecture

Python simulation → Azure Database for MySQL Flexible Server (8.4) → validated SQL views → encrypted, read-only CSV export → Excel workbook with two named tables → Power BI semantic model → interactive report.

- 10 relational tables, 11 foreign-key constraints, 31,601 operational records plus 20 reference records.
- 24 passing SQL validation checks: 10 record-count checks and 14 lifecycle/governance checks.
- SQL common table expressions, window functions, pre-aggregations, and explicit SLA and recurrence definitions.
- Two reporting grains (incident and enforcement decision) with an active one-to-many relationship and ten DAX measures.
- Least-privilege database account, server identity-verified TLS, restricted client firewall, and no database credentials in this repository.

See the [architecture overview](docs/architecture-overview.md) for the design and security trade-offs.

## Reproduce the project

Use Python 3 and an isolated MySQL 8.4 environment. Do not run the initial schema or seed scripts against a populated database. Azure is optional for reproducing the SQL locally; if deploying in Azure, review eligibility, cost, and network restrictions first.

1. Generate the fixed synthetic dataset with `python3 scripts/generate_synthetic_data.py` (seed 20261221). The generated CSVs and SQL seed are provided under `data/synthetic/`.
2. Create an empty database named `ai_safety_analytics` with character set `utf8mb4` and collation `utf8mb4_0900_ai_ci`.
3. As an authorized schema owner, run `sql/mysql/01_reference_schema.sql`, `02_incident_schema.sql`, then `03_enforcement_schema.sql` in that order. Reference rows are seeded by the first script.
4. Run `data/synthetic/seed.sql` once, then `sql/mysql/04_validate_data.sql`. Confirm every result is PASS before building the analytics views.
5. Run `sql/mysql/05_incident_analytics.sql` and `06_enforcement_analytics.sql`. Confirm one record per incident and one per decision.
6. Export the two views with the restricted read-only account, or use the provided CSV snapshots under `data/powerbi/`. The [architecture overview](docs/architecture-overview.md) documents how to configure the export without embedding credentials or endpoints.
7. Follow the [Power BI model guide](docs/powerbi-model.md) for workbook import, types, relationship, DAX measures, and expected totals.

The original SQL Server schema drafts remain in `sql/` for historical context; the implemented and tested dialect is in `sql/mysql/`.

## Documentation

| Document | Purpose |
|---|---|
| [Project charter](docs/project-charter.md) | Objective, scope, constraints and success criteria |
| [Incident taxonomy](docs/incident-taxonomy.md) | Fictional risk classification |
| [Incident lifecycle](docs/incident-lifecycle.md) | Review, escalation, enforcement and appeals |
| [Relational data model](docs/data-model.md) | SQL entities and relationships |
| [Architecture decision](docs/architecture-decision.md) | Migration from Azure SQL Database to MySQL |
| [Architecture overview](docs/architecture-overview.md) | Pipeline, validation, security and trade-offs |
| [Power BI model guide](docs/powerbi-model.md) | Reproducible reporting semantics and DAX |
| [Executive case study](docs/executive-case-study.md) | Simulated findings, proposed actions and success measures |

## Limitations

This is a point-in-time synthetic exercise, not a live production or monitoring system. The incident volume trend was intentionally generated. Completed SLA percentages exclude pending milestones (including overdue open cases); appeal overturn rates use resolved appeals only; recurrence uses completed eligible 30-day windows and is descriptive, not causal. The web report relies on manual snapshot imports, and the screenshots show rounded display units for large counts. Exact values are listed above.
