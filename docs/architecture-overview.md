# Architecture overview

## Data flow

```mermaid
flowchart LR
    A[Python synthetic simulator] --> B[Azure MySQL 8.4: 10 tables]
    B --> C[24 SQL validation checks]
    C --> D[Incident and decision analytics views]
    D --> E[Read-only TLS-verified CSV export]
    E --> F[Excel workbook: two named tables]
    F --> G[Power BI semantic model]
    G --> H[Operations and enforcement report]
```

### Relational design

```mermaid
erDiagram
    RISK_CATEGORIES ||--o{ POLICY_RULES : classifies
    RISK_CATEGORIES ||--o{ INCIDENTS : classifies
    SEVERITY_LEVELS ||--o{ INCIDENTS : prioritizes
    INCIDENTS ||--o{ EVIDENCE_SIGNALS : contains
    INCIDENTS ||--o{ INCIDENT_REVIEWS : receives
    INCIDENTS ||--o{ ESCALATIONS : receives
    POLICY_RULES o|--o{ INCIDENT_REVIEWS : informs
    SEVERITY_LEVELS ||--o{ INCIDENT_REVIEWS : reassesses
    INCIDENT_REVIEWS ||--o{ ENFORCEMENT_ACTIONS : informs
    ENFORCEMENT_ACTIONS ||--o{ APPEALS : receives
    ENFORCEMENT_ACTIONS ||--o{ MITIGATION_EVALUATIONS : receives
```

The simulator creates fictional incidents, evidence metadata, human reviews, escalations, decisions, appeals, and follow-up evaluations. Initial severity determines simulated response and resolution SLA thresholds. Latest reviewed severity is retained separately.

## Reporting layer

| View | Grain | Rows | Key |
|---|---|---:|---|
| `vw_incident_snapshot` | One row per incident | 5,000 | `incident_id` |
| `vw_enforcement_snapshot` | One row per decision (including No Action) | 4,845 | `action_id` |

Incident-level joins aggregate child records first to avoid inflated counts. SQL window functions select the most recent human review/appeal; tie-breaking uses the record ID. All generated events were checked against the fixed exclusive cutoff (December 1, 2026). The views are designed for this fixed snapshot, not a general historical time-travel query.

## Security and implementation decision

- Azure MySQL Flexible Server was deployed on the Burstable B1ms tier, with 20 GiB storage, locally redundant backups, and service-managed encryption.
- A public endpoint is restricted to the developer's allowed client IP; access is not opened to all internet IPs.
- The dedicated read-only export account has SELECT and SHOW VIEW permissions on the project database and requires SSL. The client uses `VERIFY_IDENTITY` with a trusted CA bundle; password input is prompted and not stored in code.
- The Power BI service connector encountered a provider error. Rather than broadening network access or creating additional paid infrastructure, the project uses a verified CSV-to-Excel import path. The failure's exact root cause was not established.
- This is a development environment without production high availability, a gateway, live refresh, or a deployment SLA. The data is entirely synthetic. Free-service limits and costs still require monitoring.

No infrastructure identifiers, account details, credentials, or private file URLs are needed in public documentation.

## Export configuration

On a device with permission to reach the database, install an appropriate MySQL 8.4 client and configure its trusted Azure CA bundle. Use local environment variables; don't commit host-specific values:

```bash
export AZURE_MYSQL_HOST='your-server.mysql.database.azure.com'
export AZURE_MYSQL_USER='pbi_reader'
export MYSQL_CLIENT='/path/to/mysql'
export AZURE_MYSQL_CA="$HOME/.azure-mysql/azure-ca.pem"
python3 scripts/export_powerbi_snapshots.py
```

The export requests the password interactively, queries both views in a consistent read-only transaction, validates row counts, key uniqueness, synthetic flags and incident references, and writes two local CSVs. The script is tailored to the fixed 5,000-incident simulation, so adjust expected counts in a new scenario. The published version uses local environment settings in place of the original machine-specific configuration.

## Validation evidence

| Check | Outcome |
|---|---|
| Relational schema | 10 tables, 11 foreign-key constraints |
| Data load | 31,601 operational records + 20 reference rows |
| SQL row count checks | 10/10 PASS |
| SQL lifecycle and integrity checks | 14/14 PASS; zero reported violations |
| Snapshot exports | 5,000 incidents and 4,845 decisions; unique primary keys and no unmatched incident references |
| Power BI semantic model | Reconciled to SQL and date period Jan–Nov 2026 |
| Interaction test | Selecting Warning updated four enforcement cards to 893, 55, 12.73%, and 9.29%; selection cleared afterward |

These outcomes document the completed synthetic exercise and are not assertions of production readiness.
