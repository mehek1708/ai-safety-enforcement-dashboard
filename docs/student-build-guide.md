# *AI Safety Analytics Dashboard*

**A student build guide by Mehek Patel · December 2026**

> Independent learning project. All data, incidents, accounts, policies, outcomes and SLA targets are fictional. This project is not affiliated with Microsoft or AWS, and it does not monitor or take action against real users.

This handbook explains the inspiration, implementation, obstacles and results of my project. It includes commands, expected outputs, the two original Power BI report screenshots, workflow diagrams, cost comparisons, a project management perspective and student exercises.

**How to use this guide:** Choose the full Azure route or the no-cloud reporting route in chapter 05. Copy commands only after replacing any indicated placeholders with your own authorized connection details. Run checkpoints before moving on. Never share your own passwords or cloud account information.

## Table of contents

- [01 Project introduction and inspiration](#01-project-introduction-and-inspiration)
- [02 Understanding AI safety and responsible AI](#02-understanding-ai-safety-and-responsible-ai)
- [03 Why Azure rather than AWS](#03-why-azure-rather-than-aws)
- [04 Azure free service comparison and cost planning](#04-azure-free-service-comparison-and-cost-planning)
- [05 Architecture and project roadmap](#05-architecture-and-project-roadmap)
- [06 Creating the Azure database](#06-creating-the-azure-database)
- [07 Setting up tools and obtaining the repository](#07-setting-up-tools-and-obtaining-the-repository)
- [08 Secure connections and credentials](#08-secure-connections-and-credentials)
- [09 Building the relational schema](#09-building-the-relational-schema)
- [10 Generating synthetic data with Python](#10-generating-synthetic-data-with-python)
- [11 Validating data before reporting](#11-validating-data-before-reporting)
- [12 SQL analytics views and KPI definitions](#12-sql-analytics-views-and-kpi-definitions)
- [13 Preparing the Power BI data import](#13-preparing-the-power-bi-data-import)
- [14 Semantic model and DAX measures](#14-semantic-model-and-dax-measures)
- [15 Creating the two interactive dashboards](#15-creating-the-two-interactive-dashboards)
- [16 Troubleshooting and decisions made along the way](#16-troubleshooting-and-decisions-made-along-the-way)
- [17 Results and interpretation](#17-results-and-interpretation)
- [18 Project management perspective](#18-project-management-perspective)
- [19 Documenting and sharing on GitHub](#19-documenting-and-sharing-on-github)
- [20 Cloud cleanup and cost checks](#20-cloud-cleanup-and-cost-checks)
- [21 Student practice exercises](#21-student-practice-exercises)
- [22 Beginner glossary](#22-beginner-glossary)
- [23 Lessons learned and further reading](#23-lessons-learned-and-further-reading)

---

## 01 Project introduction and inspiration

While preparing for the [AWS Certified AI Business Strategist certification](https://aws.amazon.com/certification/certified-ai-business-strategist/), I began to wonder what happens after an organization introduces AI into its business. We often talk about how AI improves productivity, customer experiences, and operational efficiency. But how does a team identify misuse, manage risks, respond to safety incidents, and decide whether its safety measures are working?

I wanted to understand the operational side of responsible AI in a practical way. Instead of building another model or chatbot, I decided to simulate the work that happens around an AI system: detecting a potential safety issue, reviewing evidence, prioritizing the case, making a policy decision, handling appeals, and evaluating whether the issue recurs.

The result is the **AI Safety Enforcement & Risk Analytics Dashboard**, an end-to-end data and reporting project that answers questions such as:

- How many simulated safety incidents are occurring, and how is the volume changing?
- Which types of risk generate the most incidents?
- How many cases remain unresolved, and which ones need urgent attention?
- Are teams meeting their response and resolution service-level agreements (SLAs)?
- What enforcement decisions are made, and how often are appeals upheld or overturned?
- How often does a confirmed issue recur after an enforcement action?

The objective was to understand how technical systems, data, human oversight, and project management can work together. I designed the project as a learning exercise that another student can reproduce.

## 02 Understanding AI safety and responsible AI

AI safety is the work of reducing the risks and potential harms associated with AI systems. Responsible AI is a broader approach that includes safety, fairness, accountability, transparency, privacy, and human oversight. A dashboard cannot make an AI system safe by itself, but it can make patterns and operational gaps easier for a team to see.

In my simulation, an **incident** is a potential problem that needs investigation, not proof of a policy violation. A human review can confirm or reject a finding. A confirmed finding may lead to an enforcement action, such as a warning or temporary restriction; an appeal allows the decision to be reconsidered. Follow-up helps the team observe whether similar issues recur.

The system is strictly a data and analytics demonstration. It does not classify live content, enforce rules on real users, or train a model. The policy categories and thresholds are invented for this project, not copied from any company's private policies.

## 03 Why Azure rather than AWS

My AWS Certified AI Business Strategist exam preparation introduced me to the business questions surrounding AI. For the practical implementation, however, I deliberately chose to explore a different cloud ecosystem.

Azure gave me an opportunity to learn how cloud databases and analytics tools from Microsoft work together. I was particularly interested in the usefulness of dashboard reporting to project managers, technical teams, and decision-makers. Microsoft Power BI is relevant to this goal because it helps turn data into metrics, trends, and reports that teams can use to review performance and decide what to do next.

Industry adoption was another reason for exploring Azure. The [2026 Stack Overflow Developer Survey, cloud development data](https://survey.stackoverflow.co/2026/technology/data) reports that 25.1% of respondents to its cloud-development technology question used Microsoft Azure for substantial development work. This is a developer survey, not a survey of project managers. Separately, Microsoft's [Practice manager Power BI documentation](https://learn.microsoft.com/en-us/dynamics365/fin-ops-core/dev-itpro/analytics/practice-manager-power-bi) provides an example of Power BI reports designed for project and practice managers.

I also had access to an Azure for Students subscription and wanted to work within its available free-service allowances. I did not choose Azure because AWS is inferior. AWS could support a similar solution using its own database and reporting services; I chose Azure to broaden my knowledge and connect AI strategy to practical enterprise analytics.

### Technology stack

| Tool | What I used it for |
|---|---|
| Azure Database for MySQL Flexible Server | Hosting a relational database in the cloud |
| MySQL 8.4 and SQL | Defining tables, loading records, checking data quality, and calculating reporting metrics |
| Python 3 | Generating synthetic data automatically and exporting validated results |
| Microsoft Excel | Preparing two structured tables for Power BI import |
| Power Query | Importing the tables and setting the correct data types |
| Power BI and DAX | Creating calculations, relationships, interactive charts, and KPI cards |
| Git and GitHub | Organizing code, documentation, data, and dashboard evidence |

I built the project on a Mac using Terminal and the web version of Power BI. I did not need Power BI Desktop, a paid Copilot feature, an AI model API, or a production customer dataset.

## 04 Azure free service comparison and cost planning

Before deploying, I compared the database services and free-service meters available in my student account. The goal was to learn cloud analytics without buying unnecessary infrastructure.

| Option considered | Allowance or billing model to check | Fit for this project |
|---|---|---|
| Azure Database for MySQL Flexible Server | Student/free offer lists up to 750 eligible B1ms hours/month and 32 GB each of data and backup storage, for 12 months | **Selected and deployed.** Familiar relational SQL and suitable for a small, reproducible schema. |
| Azure Database for PostgreSQL Flexible Server | Similar published B1ms hours and storage allowances for eligible accounts | Another good relational option; would need PostgreSQL schema and connection changes. Not deployed here. |
| Azure SQL Database | My account displayed a Single Standard S0 meter of up to 31 days/month; a separate serverless free offer has different limits | First choice because of T-SQL and Microsoft analytics integration. Provisioning did not succeed in my chosen environment. |
| Azure Cosmos DB | Eligible opt-in free tier has a throughput allowance and 25 GB of storage; verify the account and API | Useful for document-oriented or other supported workloads; unnecessary for this relational design. Not deployed. |
| Local MySQL | No Azure resources required; your computer supplies compute and storage | Good alternative for students learning the SQL pipeline without cloud costs. |
| Pre-exported CSVs | No database required; Power BI access may still depend on your institution | Fastest way to reproduce the report without provisioning anything. |

**What I saw versus what another student may see:** my student account's free-service screen showed the MySQL and PostgreSQL compute, storage and locally redundant backup meters. These were subscription-specific allowances, not a promise that every configuration or account is free. The SQL Database S0 meter is also distinct from the current published serverless free offer (up to 100,000 vCore-seconds and 32 GB each of data and backup storage per eligible database per month, subject to terms). Cosmos DB's published eligible free tier includes up to 1,000 RU/s and 25 GB with free tier enabled. Do not assume these limits stack automatically.

Check the latest [Azure for Students offer](https://azure.microsoft.com/en-us/free/students), [MySQL free-account instructions](https://learn.microsoft.com/en-us/azure/mysql/flexible-server/how-to-deploy-on-azure-free-account), [Azure SQL Database free-tier FAQ](https://learn.microsoft.com/en-us/azure/azure-sql/database/free-tier-faq), and [Cosmos DB free tier](https://learn.microsoft.com/en-us/azure/cosmos-db/free-tier). Offers, regions, eligibility and quotas can change.

![Azure free services](screenshots/azure-free-tier-comparison.png)

*Comparing available Azure database services and their free usage allowances.*
### My cost-control checklist

- Check that the subscription is the intended eligible student subscription.
- Check the free-service meters and expiration in the portal, not just the advertised offer.
- Compare the estimated cost against the eligible compute SKU, storage and backup limits; check networking and any extra charges separately.
- Do not upgrade to a paid subscription or enable optional paid resources simply to finish this exercise.
- Check Cost Management and free-service usage while testing. A budget or alert is not a hard spending cap.
- Keep a copy of the data, SQL and report evidence so that the cloud service can be deleted when no longer needed.

**Checkpoint:** proceed with cloud provisioning only if you understand the selected configuration and its costs. Otherwise, choose the CSV-only or local database route.

## 05 Architecture and project roadmap

```mermaid
flowchart LR
    A[Python: fictional incident data] --> B[Azure MySQL: relational database]
    B --> C[SQL: validation and analytics views]
    C --> D[Secure read-only CSV export]
    D --> E[Excel: two named tables]
    E --> F[Power BI: semantic model and report]
    F --> G[Risk and program decisions]
```

The database records the simulated incident lifecycle. SQL simplifies and validates those records. Power BI then turns them into a report that can support a fictional safety operations review.

The reporting connection is an **imported snapshot**, not a live connection to Azure. This distinction is important because the cloud database can be removed after the project is completed, while the imported report and saved project files remain available.

### Choose a learning route

| If you want to learn… | Start here |
|---|---|
| Power BI dashboards and decision-making | Get the repository (chapter 07), then go to chapter 13 and use the included CSV exports. |
| SQL database design without Azure | Use local MySQL 8.4 and follow chapters 09–12, then use the included snapshots for reporting or adapt a local-only export. |
| Complete cloud-to-report workflow | Work through chapters 06–15 in order. |

### Milestones

1. Define questions and fictional data requirements.
2. Compare cloud options and deploy an eligible development database.
3. Create the schema and generate reproducible records.
4. Validate the data, then build the SQL views.
5. Import the data, create DAX measures and reconcile them against SQL.
6. Test the two report pages, document decisions, publish the portfolio, and retire unneeded resources.

Treat each milestone as an acceptance checkpoint. Do not build charts to hide problems in the underlying data.

## 06 Creating the Azure database

For the cloud route, use the Azure portal and create a resource group dedicated to this project. Search for **Azure Database for MySQL Flexible Server** and review the free-service option.

My development configuration was:

| Setting | Selection |
|---|---|
| Compute tier | Burstable, Standard_B1ms (1 vCore) |
| Database engine | MySQL 8.4 |
| Storage | 20 GiB, Premium File Share |
| IOPS | Minimum pre-provisioned setting available for my configuration (360) |
| High availability | Disabled for this development exercise |
| Backup | Seven-day retention, locally redundant |
| Networking | Public access restricted to my own client IP address |
| Authentication | MySQL username and password |

Choose an Azure region that is available to your subscription; my deployed server was in Austria East. Review options carefully because some cannot be changed after provisioning. I kept storage autogrow and geographically redundant backup disabled to limit unexpected resource growth in this small exercise.

The cost panel displayed a nominal estimate of approximately **$18.82/month** before applicable free allowances ($16.06 compute and $2.76 storage). My subscription showed the MySQL free-service meters: up to 750 eligible B1ms compute hours per month, 32 GB of database storage, and 32 GB of locally redundant backup storage. Eligibility, duration, region, pricing, and limits may differ for other students. **Do not assume an estimate will automatically be free:** check your subscription's actual free-services and cost screens before creating anything. See the [Azure MySQL free-account guide](https://learn.microsoft.com/en-us/azure/mysql/flexible-server/how-to-deploy-on-azure-free-account) and [service overview](https://learn.microsoft.com/en-us/azure/mysql/overview).

If you only want to learn the SQL and reporting workflow, a local MySQL 8.4 server is a reasonable alternative.

![Initial Azure cost](screenshots/azure-mysql-initial-cost.png)

*Initial configuration with an estimated monthly cost of $514.04.*

![Optimized Azure configuration](screenshots/azure-mysql-configuration.png)

*Optimized configuration reducing the estimated monthly cost by 96.3%, before applicable free allowances.*

### Portal procedure

1. Sign into [Azure Portal](https://portal.azure.com/) and confirm the subscription.
2. Create a dedicated resource group with a name of your choice.
3. Search for Azure Database for MySQL Flexible Server and begin creating a server. Pick an available region and unique server name.
4. Configure the development compute, storage and backup settings above; review your actual cost and free-service eligibility before creating.
5. Configure MySQL authentication; create a strong administrator password and store it privately.
6. Restrict networking to your current public client IP (see chapter 08). Do not enable unrestricted access.
7. Review and create. Wait for the deployment to succeed, then open the server overview. If a SKU or region is unavailable, stop and reassess rather than repeatedly launching extra resources.

**Checkpoint:** the portal shows a successfully deployed MySQL Flexible Server and the intended compute and storage settings. A prior failed SQL Server deployment may have left a resource; inspect the resource group before creating duplicates.

## 07 Setting up tools and obtaining the repository

1. Open the [GitHub repository](https://github.com/mehek1708/ai-safety-enforcement-dashboard).
2. Select **Code → Download ZIP**, extract it, and open the project folder in your terminal.
3. Install Python 3 and a MySQL 8.4-compatible client if you plan to recreate the database. On macOS with Homebrew, I used:

   ```bash
   brew install mysql-client@8.4
   "$(brew --prefix mysql-client@8.4)/bin/mysql" --version
   ```

   The full executable path avoids the PATH issue that can occur with a versioned Homebrew package. Windows and Linux users should install a compatible client using the instructions for their operating system.

4. Check that you can access the Power BI service at [app.powerbi.com](https://app.powerbi.com/). Account and editing permissions vary by institution. Check your current access before starting.

### Mac terminal check

Run the following after installing Homebrew and Python 3; enter each command separately.

```bash
python3 --version
brew --version
export PATH="$(brew --prefix mysql-client@8.4)/bin:$PATH"
mysql --version
```

The PATH setting applies to the current terminal session. Alternatively, use the full executable path each time. You should see your Python 3 version and a MySQL 8.4 client version, not a command-not-found error. Run project commands from the extracted repository folder (the folder containing README.md, scripts, sql and data).

```bash
pwd
ls
ls sql/mysql
```

**Checkpoint:** the last command lists the six numbered MySQL scripts. The GitHub ZIP includes the SQL, generator and validated data, so a student does not need access to my cloud account.

## 08 Secure connections and credentials

For Azure, allow only your current public client IP in the database firewall. Do not enable all internet IP addresses or broadly allow every Azure service just to make a connector work.

Use Microsoft's current [TLS/SSL connection instructions](https://learn.microsoft.com/en-us/azure/mysql/flexible-server/security-tls-how-to-connect) to obtain the trusted root certificates for your environment and configure the CA bundle. I used identity-verified TLS so the client could verify that it was connecting to the intended server. Replace the placeholders below with your own permitted hostname, administrator username, and CA file path. Enter the password only when prompted.

```bash
mysql --host=YOUR_SERVER.mysql.database.azure.com \
  --user=YOUR_ADMIN_USER --password \
  --ssl-mode=VERIFY_IDENTITY \
  --ssl-ca=/path/to/azure-ca.pem
```

If mysql is not on your PATH, use the full client path described in chapter 07. Never include real passwords in a command, screenshot, or GitHub file.

### Verify the connection before loading anything

In the MySQL client, run:

```sql
SELECT VERSION() AS mysql_version;
SHOW SESSION STATUS LIKE 'Ssl_cipher';
```

Expected: the server returns a version and a nonempty SSL cipher. A cipher confirms encryption; the VERIFY_IDENTITY client setting is what also verifies the server identity. Obtain the root certificates from the official current Azure TLS documentation rather than bypassing validation if a certificate fails.

If you see an access-denied error, verify the username, saved password and allowed client IP. Do not print or paste a password into a shell command. My original reader password was generated by MySQL; when copying another value replaced my clipboard, I could no longer log in with the expected password. Rotating the reader password privately and testing it independently was safer than repeatedly attempting the same credentials.

**Checkpoint:** sign in successfully with the administrator, confirm TLS, and exit with `exit` when finished. Keep your administrator credential separate from the reporting account.

## 09 Building the relational schema

My first schema was written for Azure SQL Database using T-SQL. After the environment blocked that deployment, I adapted it to the MySQL dialect. I retained the relational design rather than starting over.

Examples of changes included replacing SQL Server-specific `dbo.` references, using MySQL-compatible `DATETIME(0)` instead of `DATETIME2(0)`, defining foreign keys in table-level constraints, and selecting InnoDB to enforce relationships. This is not a universal SQL Server conversion recipe; use the tested scripts in this repository.

Connect as the authorized administrator in a new, empty project database. Open the MySQL client from the project root so relative SOURCE paths work.

```sql
CREATE DATABASE ai_safety_analytics
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;
USE ai_safety_analytics;
```

In the MySQL command-line monitor:

```text
SOURCE sql/mysql/01_reference_schema.sql
SOURCE sql/mysql/02_incident_schema.sql
SOURCE sql/mysql/03_enforcement_schema.sql
```

The first script also inserts the 20 reference rows. Verify:

```sql
SHOW TABLES;
SELECT COUNT(*) AS foreign_keys
FROM information_schema.REFERENTIAL_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = 'ai_safety_analytics';
```

**Checkpoint:** ten tables and eleven foreign-key constraints. The initial schema has the reference rows but not yet the operational dataset. Do not run these creation commands over an existing database that contains work you need.

## 10 Generating synthetic data with Python

I did not collect personal information, scrape complaints, download private incident reports, or obtain real AI safety logs. Real enforcement data can contain sensitive information, so I created **synthetic data**: fictional records generated by a reproducible Python program.

The program used a fixed random seed, `20261221`, so that another student can generate the same dataset. It created incidents from January through November 2026, using an exclusive reporting cutoff of December 1, 2026, at 00:00 UTC.

I defined eight fictional risk categories, including fraud and deception, harmful content, privacy violations, and cybersecurity misuse. Each incident included a synthetic account identifier, category, severity, detection source, timestamps, and status. The simulator also generated related events such as human reviews, escalations, enforcement decisions, appeals, and follow-up evaluations.

The simulation intentionally included an increase in incident volume, category surges, different severity levels, delayed responses, and a late-November spike. These patterns were designed to make the reporting and decision-making exercise meaningful. They are not observations about a real AI service.

### Dataset structure

| Table | Rows | Purpose |
|---|---:|---|
| risk_categories | 8 | Defines the incident taxonomy |
| severity_levels | 4 | Defines severity and fictional SLA thresholds |
| policy_rules | 8 | Defines fictional review policies |
| incidents | 5,000 | Stores the original incidents |
| evidence_signals | 10,705 | Stores synthetic detection metadata |
| incident_reviews | 5,830 | Records review findings |
| escalations | 2,224 | Tracks escalations to fictional teams |
| enforcement_actions | 4,845 | Records decisions, including No Action |
| appeals | 425 | Records requests for reconsideration and outcomes |
| mitigation_evaluations | 2,572 | Records eligible 30-day follow-up evaluations |

In total, there are **31,601 operational records and 20 reference records**. I used 10 relational tables and 11 foreign-key constraints to ensure that related records refer to valid parent records. For example, an appeal must refer to an existing enforcement decision.

### Visual: how a simulated safety case moves through the system

```mermaid
flowchart TD
    A[Potential safety incident] --> B[Evidence metadata]
    A --> C[Human review]
    B --> C
    A -. Optional escalation .-> D[Specialist team]
    C --> E{Policy decision}
    E --> F[No Action]
    E --> G[Enforcement decision]
    G -. If applied and appealed .-> H[Independent appeal review]
    G -. If eligible and window complete .-> I[30-day follow-up evaluation]
```

This is a simplified picture of the relationships, not a mandatory sequence for every incident. Escalation, appeal, and follow-up are optional; their eligibility and timing are modeled separately.

The full generator and source files are in [scripts/](../scripts/) and [data/synthetic/](../data/synthetic/). The [data model](data-model.md) explains the relationships.

### Generate and load the records

From a separate terminal in the project root:

```bash
python3 scripts/generate_synthetic_data.py
ls data/synthetic
```

The generator creates CSVs, metadata and a MySQL seed script. The seed contains the exact operational records; the reference records are inserted by the reference schema script.

In the MySQL monitor connected to your newly created project database:

```text
SOURCE data/synthetic/seed.sql
```

Do not repeat the seed load into an already populated database. Keep the baseline dataset unchanged if you want to reproduce my results.

**Checkpoint:** 5,000 fictional incidents and 31,601 operational records across the seven event tables. The synthetic data is designed for learning, not a representative sample of actual usage.

## 11 Validating data before reporting

Before building charts, run the validation script in the MySQL monitor:

```text
SOURCE sql/mysql/04_validate_data.sql
```

The expected result is 10 passing record-count checks and 14 passing lifecycle or governance checks, with zero reported violations. These checks cover such things as valid chronology, review decisions, appeals, and follow-up eligibility.

![SQL validation](screenshots/sql-validation-results.png)

*All 24 SQL validation checks passed.*

Here is an excerpt of the expected validation output, transcribed from my successful SQL results (not a replacement screenshot):

```text
table_name               expected_rows  actual_rows  result
risk_categories                      8            8  PASS
severity_levels                      4            4  PASS
policy_rules                         8            8  PASS
incidents                         5000         5000  PASS
evidence_signals                 10705        10705  PASS
incident_reviews                  5830         5830  PASS
escalations                       2224         2224  PASS
enforcement_actions               4845         4845  PASS
appeals                            425          425  PASS
mitigation_evaluations            2572         2572  PASS
```

Examples of the 14 other checks include incident chronology and reporting cutoff, evidence availability, human review chronology, confirmed policy matches, use of the final review for enforcement, independent appeals, reversals, completed evaluation windows and reconciliation of recurrence. All had zero violations.

**Checkpoint:** all 24 checks pass. A FAIL is a blocker: identify whether the reference seeds, database, data generation or import differed from the baseline. Do not edit expected counts just to turn a FAIL into PASS.

## 12 SQL analytics views and KPI definitions

Run the following in the validated database:

```text
SOURCE sql/mysql/05_incident_analytics.sql
SOURCE sql/mysql/06_enforcement_analytics.sql
```

These scripts create two database views (saved queries with a table-like result).

| View | Expected result |
|---|---:|
| vw_incident_snapshot | 5,000 rows, one row per incident |
| vw_enforcement_snapshot | 4,845 rows, one row per decision |

The difference between the two views is important. An incident can have multiple related events, so SQL must combine those records carefully before calculating totals. Otherwise, joining evidence, reviews, and decisions can accidentally multiply the number of incidents.

Detailed SQL design and validation results appear in the [architecture overview](architecture-overview.md).

The views were also reconciled against specific business KPIs. The incident view produced 5,000 records and 5,000 distinct incidents, with 4,794 resolved, 206 open, and 27 high-risk open cases. The enforcement view contained 4,845 decision rows and 4,845 distinct decision IDs; 3,089 were actual enforcement decisions (excluding No Action), and 3,087 had ever been applied.

![Incident analytics](screenshots/sql-incident-analytics.png)

*Validating incident counts, backlog and SLA compliance.*

![Enforcement analytics](screenshots/sql-enforcement-analytics.png)

*Analyzing enforcement decisions, appeals and recurrence rates.*

```sql
SELECT COUNT(*) AS rows_loaded,
       COUNT(DISTINCT incident_id) AS unique_incidents
FROM ai_safety_analytics.vw_incident_snapshot;

SELECT COUNT(*) AS rows_loaded,
       COUNT(DISTINCT action_id) AS unique_decisions
FROM ai_safety_analytics.vw_enforcement_snapshot;
```

**Checkpoint:** expect 5000/5000 and 4845/4845. One row per key, called the *grain*, is what prevents accidentally inflating the report.

## 13 Preparing the Power BI data import

**CSV-only route:** download the two already-generated CSV files in [data/powerbi/](../data/powerbi/) and skip the reader-account and export commands below. Continue at the Excel workbook instructions. You do not need a database, database password, or Azure subscription for this route.

For a fresh Azure export, create a dedicated database account that can read the project views but cannot modify records. With the administrator in the MySQL monitor, for example:

```sql
CREATE USER 'pbi_reader'@'%'
  IDENTIFIED BY RANDOM PASSWORD REQUIRE SSL;
GRANT SELECT, SHOW VIEW ON ai_safety_analytics.*
  TO 'pbi_reader'@'%';
```

Save the generated password privately using a password manager. The firewall must still restrict access to permitted client IPs; the database-level host pattern is not a reason to open the network. If the account already exists, do not run CREATE USER again. Use the existing authorized reader or safely rotate its password.

Run the repository's portable [export script](../scripts/export_powerbi_snapshots.py) from the terminal using your own local connection settings:

```bash
export AZURE_MYSQL_HOST='your-server.mysql.database.azure.com'
export AZURE_MYSQL_USER='pbi_reader'
export MYSQL_CLIENT="$(brew --prefix mysql-client@8.4)/bin/mysql"
export AZURE_MYSQL_CA='/path/to/azure-ca.pem'
python3 scripts/export_powerbi_snapshots.py
```

On another operating system, use the path of your installed client in place of the Homebrew path. The script prompts for the password, validates the records and exports two CSVs. The exact actual cloud export was verified in this project; the repository version removes machine-specific configuration and has been syntax-checked.

Create an Excel workbook containing the two CSV datasets, each on its own worksheet, with these **named Excel tables** (using Insert → Table and the table naming option):

- `vw_incident_snapshot`
- `vw_enforcement_snapshot`

Preserve the column headers, null values, and date/time values. Check that both tables contain the expected numbers of data rows. Save the workbook as an .xlsx file.

### Reader-account verification

If you created the dedicated reporting account, verify the grants and the read operation separately. In the administrator's MySQL monitor:

```sql
SHOW GRANTS FOR 'pbi_reader'@'%';
```

If a known reader credential needs rotating, use the following only for your own project account. Save the new random password privately; rotation invalidates the previous password for that account.

```sql
ALTER USER 'pbi_reader'@'%'
  IDENTIFIED BY RANDOM PASSWORD REQUIRE SSL;
```

When entering the prompted password, the terminal will not show characters. For the Azure export, successful output includes:

```text
vw_incident_snapshot: 5,000 rows exported
vw_enforcement_snapshot: 4,845 rows exported
PASS: row counts, unique keys, synthetic-only rows and relationship.
```

### Prepare the Excel file

Open each CSV in a worksheet. Confirm the first row is treated as headers; preserve any empty cells and use the dates as dates instead of arbitrary numbers. Convert each range to an Excel table, name it exactly as indicated above, and save both tables together. Do not combine the incident and enforcement CSVs into a single sheet or append them to one another.

**Checkpoint:** the incident table has 5,000 data rows and 48 columns; enforcement has 4,845 and 46. Header rows are not included in the data counts.

## 14 Semantic model and DAX measures

1. In the Power BI service, create a report from an Excel workbook and choose your saved workbook.
2. Select the two named table objects, rather than duplicate worksheet entries. Click **Transform**.
3. Rename the queries **Incidents** and **Enforcement**.
4. Correct the data types in Power Query: IDs and counts are whole numbers, category names are text, durations are decimals, and date/time fields use date or datetime types. Accept or replace the automatically generated type step as appropriate.
5. Save the queries and open the semantic model. A semantic model is the reporting layer that describes how data tables relate to each other and how metrics are calculated.
6. Create or edit the active one-to-many relationship from `Incidents[incident_id]` (one) to `Enforcement[incident_id]` (many), with single-direction filtering from Incidents.
7. Create the ten DAX measures using the code in the [Power BI model guide](powerbi-model.md). Format the four percentage measures with two decimal places.
8. Reconcile row counts, date range, and KPI values with the expected results in that guide.

![Power Query](screenshots/power-query-import.png)

*Importing and transforming the synthetic datasets using Power Query.*

The relationship is one-to-many because there may eventually be more than one decision for an incident, even though this particular simulation currently has no more than one decision per incident.

![Initial relationship](screenshots/powerbi-initial-relationship.png)

*The initially detected one-to-one relationship before correction.*

![DAX measure](screenshots/dax-response-sla.png)

*Creating the response SLA compliance measure using DAX.*

### Example measures

Use New measure in the semantic model editing view, creating each formula separately. These are examples; the [complete DAX definitions](powerbi-model.md#dax-measures) contain all ten measures.

```dax
Total Incidents = COUNTROWS(Incidents)
```

```dax
Open Backlog =
CALCULATE([Total Incidents], Incidents[incident_status] <> "Resolved")
```

```dax
Appeal Overturn % =
DIVIDE(
    SUM(Enforcement[overturned_appeal_count]),
    SUM(Enforcement[resolved_appeal_count])
)
```

Date fields should be dates, not numbers representing Excel's serial date system. In Power Query, the footer may say 99+ rows because it is a preview; use the actual model counts once saved. Verify the semantic model can be edited before trying to add relationships or measures.

```text
Incidents  (1) ──────────── (*)  Enforcement
incident_id   → single filter    incident_id
  5,000 rows                      4,845 rows
```

**Checkpoint:** totals match chapter 17, and detected_month begins in January 2026 and ends in November 2026. In my model the SQL totals and DAX totals matched exactly.

## 15 Creating the two interactive dashboards

**Page 1: Safety Operations Overview**

- KPI cards for total incidents, open backlog, high-risk backlog, response SLA, and resolution SLA.
- Line chart of incident volume by month.
- Bar chart of incidents by risk category.
- Bar chart of open cases by initial severity.

![Original safety operations report created in Power BI](screenshots/safety-operations-overview.png)

*Figure 1. My actual completed Safety Operations Overview report, using the fictional January–November 2026 dataset.*

**Page 2: Enforcement & Appeals**

- KPI cards for actual enforcement decisions, appeals submitted, appeal overturn rate, and recurrence rate.
- Bar charts comparing action types, appeal overturn rates, and 30-day recurrence.
- Exclude No Action from the enforcement actions comparison.
- Add a methodology note explaining that recurrence is descriptive, not causal.

![Original enforcement and appeals report created in Power BI](screenshots/enforcement-appeals.png)

*Figure 2. My actual completed Enforcement & Appeals report. The 3K card is rounded; the exact measure value is 3,089.*

To test the report, select the Warning bar on the enforcement page. The four cards should change to 893 decisions, 55 appeals, 12.73% overturn, and 9.29% recurrence. Clear the selection and check that the original totals return.

### How to build each visual

Open a new report from the semantic model. Ensure the report is in **Editing** mode. If the Visualizations and Data panes are collapsed, expand them. Choose a card, line chart or clustered bar chart, then add fields using the Data and Build visual panes.

| Page | Visual | Category or X-axis | Value |
|---|---|---|---|
| Operations | Cards | — | Total Incidents, Open Backlog, High Risk Backlog, Response SLA %, Resolution SLA % |
| Operations | Line | Incidents[detected_month], as the date field (not the automatic hierarchy) | Total Incidents |
| Operations | Bar | Incidents[category_name] | Total Incidents |
| Operations | Bar | Incidents[severity_name] | Open Backlog |
| Enforcement | Cards | — | Enforcement Decisions, Total Appeals, Appeal Overturn %, Recurrence 30D % |
| Enforcement | Bar | Enforcement[action_type] | Enforcement Decisions |
| Enforcement | Bar | Enforcement[action_type] | Appeal Overturn % |
| Enforcement | Bar | Enforcement[action_type] | Recurrence 30D % |

Click a blank part of the canvas before adding a new visual rather than changing an existing one. Select each visual to format its title, labels, and colors. Use a clear page title and indicate that the data is synthetic. Set display units to None if you want exact counts instead of K abbreviations. If the line chart shows just a single point labelled 2026, change its date field from Date Hierarchy to detected_month.

**Checkpoint:** there are 11 monthly data points, eight risk categories and four severity levels. Test click-to-filter behavior on the enforcement page, then clear the selection. Save the report. The original images above are actual project evidence, and your layout may look a little different.

## 16 Troubleshooting and decisions made along the way

| Challenge | What I did and why |
|---|---|
| Azure SQL Database could not be provisioned under the selected student subscription and region. | I documented the restriction, switched to Azure Database for MySQL Flexible Server, and converted the SQL schema to MySQL syntax. The original relational design was preserved, and the migrated implementation was validated. |
| The portal still showed an estimated monthly cost for an eligible configuration. | I checked the actual subscription's free-service meters, chose a small eligible compute and storage configuration, and avoided adding optional paid infrastructure. I did not treat the estimate as a guarantee of a zero bill. |
| MySQL was not installed on my Mac, and the versioned client was not on the PATH. | I installed the compatible client through Homebrew and connected using its full executable path. |
| Connection security and credential issues had to be resolved. | I added a firewall rule only for my current IP address, used a trusted CA bundle and identity-verified TLS, and set separate administrator and read-only reporting credentials. When a reporting password was no longer usable, I rotated it and verified the reader connection separately. |
| The cloud Power BI connector returned a generic provider error. | I could connect securely from my Mac, but the service's direct connector failed. The exact root cause was not established. Rather than opening the firewall to every Azure service or creating paid infrastructure, I exported validated CSVs, created an Excel workbook, and imported the snapshot into Power BI. |
| Power BI interpreted dates as Excel serial numbers. | I corrected the Power Query data types and checked that the reporting period was January–November 2026. |
| Power BI initially detected a one-to-one relationship. | I selected a one-to-many design to reflect the intended incident-to-decision structure, with filtering from Incidents to Enforcement. |
| The monthly trend chart showed one data point for all of 2026. | I changed the X-axis from the automatic date hierarchy to the actual detected-month field. The chart then showed 11 monthly data points. |
| Cloud-based report editing and Copilot had account limitations. | I used the available Power BI browser tools to build the cards, charts, formatting, and report pages manually. |
| I wanted a public GitHub portfolio without exposing private cloud details or local commit metadata. | I retained the documentation and SQL code, sanitized the export script, reviewed the repository, and uploaded a clean set of files directly through GitHub's browser interface. |

![Date hierarchy issue](screenshots/powerbi-date-hierarchy-issue.png)

*The initial chart aggregated incidents by year instead of month, producing a single data point.*

### Visual: How I resolved the Power BI connection blocker

```mermaid
flowchart TD
    A[Direct Power BI MySQL connection attempted] --> B[Provider error]
    B --> C[Local MySQL connection verified with TLS]
    C --> D[Decision: keep the restricted firewall]
    D --> E[Read-only export of the two validated views]
    E --> F[Excel workbook with two named tables]
    F --> G[Power BI snapshot import]
    G --> H[Verify row counts and measures against SQL]
    style B fill:#FFE7D8,stroke:#B56B43,color:#452510
    style H fill:#DDF3E6,stroke:#448761,color:#183D2B
```

The visual explains the technical trade-off: the manual route required an additional import step, but it preserved restricted database access and avoided a new paid gateway. The original connection failure was not diagnosed conclusively.

The most important lesson was that there is not always a single correct technical path. It is possible to adapt the implementation when a service is unavailable, as long as the final result meets the objective and the compromises are clearly documented.

### A repeatable troubleshooting method

1. Identify the exact stage that failed (deployment, login, query, export, model, or visual).
2. Test the smallest independent operation first: confirm access, run a simple SELECT, or count the imported rows.
3. Read the error and check documentation. Avoid assuming the cause of a broad provider error.
4. Choose the smallest safe fix or documented alternative.
5. Re-run the relevant checkpoint and record the decision.

For example, the direct Power BI connector showed a generic data-provider exception. Fixing the reader login from Terminal did not establish the service connection. The secure export was a deliberate change in architecture, **not proof that a specific networking or connector configuration was the root cause**. It leaves a static snapshot: new data would need to be explicitly exported and refreshed.

## 17 Results and interpretation

| Metric | Result |
|---|---:|
| Total incidents | 5,000 |
| Resolved incidents | 4,794 |
| Open backlog | 206 |
| High/critical open incidents | 27 |
| Completed response SLA compliance | 78.06% |
| Completed resolution SLA compliance | 80.50% |
| Actual enforcement decisions, excluding No Action | 3,089 |
| Appeals submitted | 425 |
| Overturned resolved appeals | 42 of 422 (9.95%) |
| Evaluated actions with confirmed 30-day recurrence | 247 of 2,572 (9.60%) |

An SLA is a defined target for how quickly a milestone should be completed. The response and resolution percentages above count completed milestones only; 17 responses and 30 resolutions were additionally open and overdue. The overturn percentage uses resolved appeals as its denominator. Recurrence counts only eligible completed 30-day observations; it excludes pending or reversed actions and incomplete observation windows.

If this were a simulated operations team review, I would prioritize the 27 high- and critical-severity open cases for human triage, investigate the intentionally generated November volume spike, review SLA delays, and examine appeals for opportunities to improve consistency.

I would not assume that the action with the lowest recurrence rate is automatically the most effective. The actions may be assigned to different types and severities of cases. A fair evaluation would require comparison across similar cases and a suitable evaluation design.

The [executive case study](executive-case-study.md) explains the proposed priorities, owners, and follow-up plan in more detail. These are illustrative recommendations, not operational improvements claimed to have been achieved in the real world.

### Turning the numbers into management questions

| Finding in the simulation | Question for a review meeting |
|---|---|
| 296 incidents in January, 546 in October, and 899 in November | Is the intended volume surge matched by sufficient review capacity? |
| 27 high/critical incidents are open (22 high, 5 critical) | Who owns triage and the deadline for each urgent case? |
| 3,874 of 4,963 completed responses met the SLA | Which types of cases contribute most to slower responses? |
| 3,859 of 4,794 completed resolutions met the SLA | What process improvements should we test? |
| 42 of 422 resolved appeals were overturned | Are review criteria, evidence quality or escalation practices worth examining? |
| 247 of 2,572 eligible evaluations had recurrence | What comparisons would be needed before concluding a mitigation is effective? |

The late-November increase is intentionally simulated. No finding establishes a real-world risk trend. An analyst should identify the numerator, denominator, cohort and time window before making any recommendation.

## 18 Project management perspective

I approached this as a small technical project rather than a collection of disconnected software tutorials. The goal was a repeatable deliverable and a clear decision-making story.

### Mini project charter

| Element | My project |
|---|---|
| Objective | Build a validated analytics pipeline and dashboard for fictitious AI safety incidents. |
| Scope | Synthetic data, relational schema, data quality, cloud or local SQL, reporting, documentation. |
| Out of scope | Real customer data, automated enforcement, training an AI model, production deployment or causal proof. |
| Constraints | Student account, Mac, cost awareness, secure access, and Power BI web tools. |
| Deliverables | SQL scripts, Python generator, validated exports, semantic model specification, two dashboard pages, GitHub guide. |
| Definition of done | All quality checks pass, the metrics reconcile, both pages respond to filters, and another student can follow the documentation. |

### Example risk and issue register

The prospective owners below are illustrative roles a real project team might assign; in this student project, I carried out the work myself.

| Risk or issue | Response and result | Illustrative owner |
|---|---|---|
| Student subscription or region blocks SQL deployment | Switch database engine while preserving the design; validate migrated schema. | Technical lead |
| Cloud costs exceed expectations | Review free-service meters; select small eligible resources; plan cleanup. | Project manager / cloud administrator |
| Credentials are mishandled | Separate admin and reader access; rotate exposed or unusable passwords; restrict network. | Security owner |
| Direct reporting connector fails | Use a validated read-only export and disclose the snapshot limitation. | Data engineer |
| Duplicate joins inflate results | Define the grain, enforce keys and compare counts. | Data quality analyst |
| Dashboard interpretation is misleading | Define SLA and recurrence denominators; avoid causal claims; test filters. | Analyst / safety lead |

### Suggested operating review

In a fictional safety program, I would use the first page to discuss workload, backlog and SLA risks. The second page would inform review consistency and follow-up priorities. I would record actions, suggested owners, due dates and a next review date. The metrics should guide further human investigation, not automatically trigger punishment.

This illustrates why project management matters in technical work: clear scope, risk handling, acceptance tests, change decisions and communication all contribute to successful delivery.

## 19 Documenting and sharing on GitHub

For a student portfolio, take clean screenshots of both report pages, include the reproducible SQL, Python scripts, synthetic data, architecture and methodology, and link the screenshots from your README. This repository is designed to be understandable even without access to the private Power BI report. GitHub's web interface can be used to [upload files or folders](https://docs.github.com/en/repositories/working-with-files/managing-files/adding-a-file-to-a-repository).

Before making a repository public, review every file for credentials, private IP addresses, account or subscription details, and personal information. Do not publish a live database connection or a school-account SharePoint link. The data generated here is fictional.



### Your publication checklist

- [ ] README states the purpose, dates and fictional-data limitations.
- [ ] Both dashboard screenshots display correctly.
- [ ] SQL scripts and Python generator are included.
- [ ] Synthetic data and snapshots are reproducible.
- [ ] The data model, architecture and DAX definitions are linked.
- [ ] The student guide explains the main implementation and troubleshooting steps.
- [ ] Credentials, private account details and raw cloud screenshots with personal identifiers are excluded.

I used GitHub's web interface to create a repository and upload the prepared project files and folders. After committing, I confirmed the README and dashboard evidence were accessible. You can use this workflow without Git CLI if you're new to version control. For a public portfolio, check the page while signed out or in a private browser to verify a visitor can see the guide without your credentials.

The two report screenshots in this guide are from my actual build. Terminal and validation excerpts are presented as readable transcriptions of project outputs, and the diagrams explain the workflow rather than representing portal screenshots.

## 20 Cloud cleanup and cost checks

When the cloud database is no longer needed, save the seed SQL, validated exports, report evidence, and scripts before removing the project's Azure resources. Delete only the dedicated project resource group if everything inside it belongs to the project and you are certain you no longer need the deployed database. Deletion removes the cloud server and data; recreating it requires redeployment. You do not need to cancel an entire student subscription for a completed project. A stopped Azure MySQL server may restart after 30 days, and storage remains allocated; see [Azure MySQL stop/start guidance](https://learn.microsoft.com/en-us/azure/mysql/flexible-server/how-to-stop-start-server-portal). Review cost usage and confirm resource deletion in your portal.

### Safe end-of-project sequence

1. Verify that your saved Power BI report is using the imported workbook rather than a live MySQL query.
2. Preserve the repository, validated CSVs and report screenshots.
3. Inspect the dedicated resource group's resource list. In my project the group contained the MySQL server and the earlier SQL Server provisioning resource.
4. If you no longer require either resource and have confirmed everything in the group is yours for this project, follow the [Azure resource group deletion instructions](https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/delete-resource-group) in the portal. Read the confirmation carefully.
5. Verify deletion and then review the subscription's cost screens. Previously incurred charges, if any, do not disappear when resources are deleted.

**Checkpoint:** no unneeded project cloud resources remain. Keep the student subscription if you want to use eligible services for future projects. Cloud cleanup was a planned final step, not a prerequisite for the portfolio report.

## 21 Student practice exercises

Use a copy of the repository for experiments so that the original reference results remain comparable.

| Exercise | What to do | Expected check |
|---|---|---|
| Reproduce the data | Run the Python generator and compare table counts with chapter 10. | 5,000 incidents and the same baseline counts. |
| Validate the schema | Run the table, foreign-key and validation commands. | 10 tables, 11 foreign keys, 24 passing checks. |
| Investigate high-risk backlog | Filter severity and unresolved incident status in your report or write a SQL query. | 27 high/critical cases in total. |
| Create an overdue response KPI | Add the DAX measure below to a new card. | 17 open overdue responses. |
| Compare action categories | Select Warning and check the four enforcement cards. | 893 decisions, 55 appeals, 12.73% overturn and 9.29% recurrence. |
| Practice interpretation | Compare recurrence rates and show the size of each evaluated cohort. | Explain why the rates do not establish causal effectiveness. |
| Write a project status update | Summarize one risk, one issue, one decision and one next step. | Clear proposed owner and acceptance criterion. |
| Extend the simulation | In a separate copy, change the generator's scenario and design new data checks. | Clearly identify new counts; do not reuse baseline expectations as though unchanged. |

Example optional KPI (create it as a new measure):

```dax
Open Overdue Responses =
CALCULATE(
    [Total Incidents],
    Incidents[response_sla_state] = "Open overdue"
)
```

Before using any filter value, check the distinct values in that column. The baseline uses the SLA state label produced by the SQL view. For a follow-up exercise, explain why this open-case count is intentionally separate from completed response SLA compliance.

**Reflection questions:** What would you do differently if your institution did not provide Azure access? How would you design the pipeline if incidents could have multiple enforcement decisions? What additional data and safeguards would a real safety team need?

## 22 Beginner glossary

| Term | Meaning in simple language |
|---|---|
| AI safety | Reducing the potential harms and risks of AI. |
| Incident | A reported or detected issue requiring review. |
| Evidence signal | Metadata that helps a reviewer investigate an incident. |
| Severity | How serious the issue is judged to be. |
| Policy | A rule that guides review and decisions. |
| Human oversight | People reviewing decisions and retaining responsibility. |
| Enforcement | An action taken in response to a policy decision. |
| Appeal | A request to reconsider a decision. |
| Recurrence | A subsequent confirmed issue in the defined follow-up window. |
| Backlog | Cases that are not yet resolved. |
| SLA | Service-level agreement; a target for completing a defined milestone. |
| Synthetic data | Artificially generated records, not real user data. |
| SQL | A language used to define, query and manage relational data. |
| Relational database | A database of connected tables. |
| Primary key | A unique identifier for each row. |
| Foreign key | A reference to a valid row in another table. |
| Grain | What one row represents in a dataset. |
| View | A saved SQL query presented like a table. |
| CSV | A plain-text file of rows and columns separated by delimiters. |
| Null | A missing or not-applicable value, not automatically zero. |
| TLS | Encryption and authentication for a network connection when properly configured. |
| Firewall | Rules controlling which network connections are allowed. |
| Compute / vCore | Processing capacity; a vCore is a virtual processor unit. |
| Storage / IOPS | Disk space and input/output operations per second. |
| Free quota | A limited eligible usage allowance, subject to offer conditions. |
| Power Query | Power BI's tool for importing and transforming data. |
| Semantic model | The tables, relationships and calculations used in reports. |
| Cardinality | Whether one or many rows can match rows in another table. |
| DAX | Data Analysis Expressions, the measure/calculation language used by Power BI. |
| KPI | Key performance indicator; a metric selected to track an objective. |
| Snapshot | A saved view of data at a particular cutoff, rather than a live feed. |
| RU/s | Request units per second, a throughput measure used by Cosmos DB. |

## 23 Lessons learned and further reading

This project helped me understand that responsible AI is not only about creating an intelligent model. It also requires processes for identifying risks, reviewing cases, making consistent decisions, measuring performance, protecting data, and tracking outcomes.

From a technical perspective, I learned to design a relational database, configure cloud connectivity, generate and validate synthetic data, use SQL analytics, and build an interactive Power BI report.

From a project management perspective, I learned how to define scope and success criteria, choose tools based on constraints, document architecture decisions, handle blockers, manage costs, coordinate the logic between data and reporting, and translate findings into actionable priorities.

The goal was not to build a production AI safety system. It was to take a business question from my AI strategy studies and transform it into a working, documented, and reproducible technical project.

### Repository reading list

- [Project README](../README.md)
- [Project charter](project-charter.md)
- [Architecture decision](architecture-decision.md)
- [Architecture overview](architecture-overview.md)
- [Data model](data-model.md)
- [Incident taxonomy](incident-taxonomy.md)
- [Incident lifecycle](incident-lifecycle.md)
- [Complete Power BI model and DAX](powerbi-model.md)
- [Executive case study and follow-up plan](executive-case-study.md)

### Official resources for students

- [AWS Certified AI Business Strategist](https://aws.amazon.com/certification/certified-ai-business-strategist/)
- [Azure for Students](https://azure.microsoft.com/en-us/free/students)
- [Azure MySQL free-account deployment](https://learn.microsoft.com/en-us/azure/mysql/flexible-server/how-to-deploy-on-azure-free-account)
- [Azure MySQL TLS connection guidance](https://learn.microsoft.com/en-us/azure/mysql/flexible-server/security-tls-how-to-connect)
- [Azure SQL Database free-tier FAQ](https://learn.microsoft.com/en-us/azure/azure-sql/database/free-tier-faq)
- [Cosmos DB free-tier guidance](https://learn.microsoft.com/en-us/azure/cosmos-db/free-tier)
- [MySQL 8.4 reference manual](https://dev.mysql.com/doc/refman/8.4/en/)
- [Microsoft Learn: Power BI](https://learn.microsoft.com/en-us/power-bi/)
- [Microsoft Learn: DAX](https://learn.microsoft.com/en-us/dax/)
- [2026 Stack Overflow Developer Survey](https://survey.stackoverflow.co/2026/technology/data)
- [GitHub documentation: adding a file](https://docs.github.com/en/repositories/working-with-files/managing-files/adding-a-file-to-a-repository)

I hope this guide helps other students see how a question from AI business strategy can become an achievable technical project. You do not need to choose the same cloud provider or have a perfect first attempt. Start with a clear question, build safely, validate your data, and explain the decisions you made.
