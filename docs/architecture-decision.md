# Database Architecture Decision

Date: December 21, 2026

## Decision
Use Azure Database for MySQL Flexible Server.

## Rationale
Azure SQL Database free-tier provisioning encountered
regional and subscription restrictions.

MySQL preserves the relational architecture while
allowing deployment on Microsoft Azure.

## Verified Outcomes
- Secure, identity-verified TLS connectivity
- 10 relational tables deployed
- 11 foreign key constraints created

## Trade-offs
- SQL dialect migration required
- Direct Power BI connector did not establish a connection; validated manual CSV-to-Excel import and Power BI semantic model/report instead
- Free-tier usage and costs require monitoring

See [architecture overview](architecture-overview.md) for the implemented data flow and validation evidence.
