# From AI Business Strategy to an AI Safety Analytics Dashboard

**A student project walkthrough by Mehek Patel · December 2026**

> Independent learning project. All data, incidents, accounts, policies, outcomes, and SLA targets in this project are fictional. It is not affiliated with Microsoft or AWS, and it does not monitor or take action against real users.

## 1. What is this project about, and why did I build it?

While studying AI Business Strategy through AWS, I began to wonder what happens after an organization introduces AI into its business. We often talk about how AI improves productivity, customer experiences, and operational efficiency. But how does a team identify misuse, manage risks, respond to safety incidents, and decide whether its safety measures are working?

I wanted to understand the operational side of responsible AI in a practical way. Instead of building another model or chatbot, I decided to simulate the work that happens around an AI system: detecting a potential safety issue, reviewing evidence, prioritizing the case, making a policy decision, handling appeals, and evaluating whether the issue recurs.

The result is the **AI Safety Enforcement & Risk Analytics Dashboard**, an end-to-end data and reporting project that answers questions such as:

- How many simulated safety incidents are occurring, and how is the volume changing?
- Which types of risk generate the most incidents?
- How many cases remain unresolved, and which ones need urgent attention?
- Are teams meeting their response and resolution service-level agreements (SLAs)?
- What enforcement decisions are made, and how often are appeals upheld or overturned?
- How often does a confirmed issue recur after an enforcement action?

The objective was to understand how technical systems, data, human oversight, and project management can work together. I designed the project as a learning exercise that another student can reproduce.

## 2. Why Microsoft Azure instead of AWS?

My AWS AI Business Strategy studies introduced me to the business questions surrounding AI. For the practical implementation, however, I deliberately chose to explore a different cloud ecosystem.

Azure gave me an opportunity to learn how cloud databases and analytics tools from Microsoft work together. I was particularly interested in the usefulness of dashboard reporting to project managers, technical teams, and decision-makers. Microsoft Power BI is relevant to this goal because it helps turn data into metrics, trends, and reports that teams can use to review performance and decide what to do next.

Industry adoption was another reason for exploring Azure. The [2026 Stack Overflow Developer Survey, cloud development data](https://survey.stackoverflow.co/2026/technology/data) reports that 25.1% of respondents to its cloud-development technology question used Microsoft Azure for substantial development work. This is a developer survey, not a survey of project managers. Separately, Microsoft's [Practice manager Power BI documentation](https://learn.microsoft.com/en-us/dynamics365/fin-ops-core/dev-itpro/analytics/practice-manager-power-bi) provides an example of Power BI reports designed for project and practice managers.

I also had access to an Azure for Students subscription and wanted to work within its available free-service allowances. I did not choose Azure because AWS is inferior. AWS could support a similar solution using its own database and reporting services; I chose Azure to broaden my knowledge and connect AI strategy to practical enterprise analytics.

## 3. The tools I used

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

## 4. How the system works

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

## 5. How did I collect the data?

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

## 6. How to reproduce this project

You can either recreate the complete cloud pipeline or start with the provided CSV snapshots to learn Power BI without provisioning a database. The second option is useful if you do not have access to Azure or do not want to incur any costs.

### Step A — Obtain the project and prepare your tools

1. Open the [GitHub repository](https://github.com/mehek1708/ai-safety-enforcement-dashboard).
2. Select **Code → Download ZIP**, extract it, and open the project folder in your terminal.
3. Install Python 3 and a MySQL 8.4-compatible client if you plan to recreate the database. On macOS with Homebrew, I used:

   ```bash
   brew install mysql-client@8.4
   "$(brew --prefix mysql-client@8.4)/bin/mysql" --version
   ```

   The full executable path avoids the PATH issue that can occur with a versioned Homebrew package. Windows and Linux users should install a compatible client using the instructions for their operating system.

4. Check that you can access the Power BI service at [app.powerbi.com](https://app.powerbi.com/). Account and editing permissions vary by institution. Check your current access before starting.

### Step B — Choose a database environment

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

The cost panel displayed a nominal estimate of approximately $18.82/month before applicable free allowances. My subscription showed the MySQL free-service meters: up to 750 eligible B1ms compute hours per month, 32 GB of database storage, and 32 GB of locally redundant backup storage. Eligibility, duration, region, pricing, and limits may differ for other students. **Do not assume an estimate will automatically be free:** check your subscription's actual free-services and cost screens before creating anything. See the [Azure MySQL free-account guide](https://learn.microsoft.com/en-us/azure/mysql/flexible-server/how-to-deploy-on-azure-free-account) and [service overview](https://learn.microsoft.com/en-us/azure/mysql/overview).

If you only want to learn the SQL and reporting workflow, a local MySQL 8.4 server is a reasonable alternative.

### Step C — Connect securely and generate the data

For Azure, allow only your current public client IP in the database firewall. Do not enable all internet IP addresses or broadly allow every Azure service just to make a connector work.

Use Microsoft's current [TLS/SSL connection instructions](https://learn.microsoft.com/en-us/azure/mysql/flexible-server/security-tls-how-to-connect) to obtain the trusted root certificates for your environment and configure the CA bundle. I used identity-verified TLS so the client could verify that it was connecting to the intended server. Replace the placeholders below with your own permitted hostname, administrator username, and CA file path. Enter the password only when prompted.

```bash
mysql --host=YOUR_SERVER.mysql.database.azure.com \
  --user=YOUR_ADMIN_USER --password \
  --ssl-mode=VERIFY_IDENTITY \
  --ssl-ca=/path/to/azure-ca.pem
```

If mysql is not on your PATH, substitute the full client path shown in Step A. Never include real passwords in a command, screenshot, or GitHub file.

Generate the dataset from a separate terminal in the project root:

```bash
python3 scripts/generate_synthetic_data.py
```

The generator creates the CSV files, metadata, and `seed.sql` inside `data/synthetic/`.

### Step D — Create and populate the database

From your MySQL session, connected as the authorized schema administrator, create a **new empty** project database. Start the MySQL client from the project root so relative paths in the following commands resolve correctly.

```sql
CREATE DATABASE ai_safety_analytics
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;
USE ai_safety_analytics;
```

In the MySQL command-line monitor, run the schema scripts in order, then the seed file:

```text
SOURCE sql/mysql/01_reference_schema.sql;
SOURCE sql/mysql/02_incident_schema.sql;
SOURCE sql/mysql/03_enforcement_schema.sql;
SOURCE data/synthetic/seed.sql;
```

The first script inserts the reference categories, severities, and policies. The remaining scripts create the operational tables, and the seed file inserts the synthetic events. Do not repeat the seed load against the already populated database. The original files under `sql/` are older SQL Server drafts; use the tested MySQL versions in `sql/mysql/`.

### Step E — Verify the data and create the analytics

Before building charts, run the validation script in the MySQL monitor:

```text
SOURCE sql/mysql/04_validate_data.sql;
```

The expected result is 10 passing record-count checks and 14 passing lifecycle or governance checks, with zero reported violations. These checks cover such things as valid chronology, review decisions, appeals, and follow-up eligibility.

Next, run:

```text
SOURCE sql/mysql/05_incident_analytics.sql;
SOURCE sql/mysql/06_enforcement_analytics.sql;
```

These scripts create two database views (saved queries with a table-like result).

| View | Expected result |
|---|---:|
| vw_incident_snapshot | 5,000 rows, one row per incident |
| vw_enforcement_snapshot | 4,845 rows, one row per decision |

The difference between the two views is important. An incident can have multiple related events, so SQL must combine those records carefully before calculating totals. Otherwise, joining evidence, reviews, and decisions can accidentally multiply the number of incidents.

Detailed SQL design and validation results appear in the [architecture overview](architecture-overview.md).

### Step F — Prepare the reporting files

The hosted database is not required for this step if you use the already-generated exports in [data/powerbi/](../data/powerbi/).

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

### Step G — Build the Power BI semantic model

1. In the Power BI service, create a report from an Excel workbook and choose your saved workbook.
2. Select the two named table objects, rather than duplicate worksheet entries. Click **Transform**.
3. Rename the queries **Incidents** and **Enforcement**.
4. Correct the data types in Power Query: IDs and counts are whole numbers, category names are text, durations are decimals, and date/time fields use date or datetime types. Accept or replace the automatically generated type step as appropriate.
5. Save the queries and open the semantic model. A semantic model is the reporting layer that describes how data tables relate to each other and how metrics are calculated.
6. Create or edit the active one-to-many relationship from `Incidents[incident_id]` (one) to `Enforcement[incident_id]` (many), with single-direction filtering from Incidents.
7. Create the ten DAX measures using the code in the [Power BI model guide](powerbi-model.md). Format the four percentage measures with two decimal places.
8. Reconcile row counts, date range, and KPI values with the expected results in that guide.

The relationship is one-to-many because there may eventually be more than one decision for an incident, even though this particular simulation currently has no more than one decision per incident.

### Step H — Build and test both report pages

**Page 1: Safety Operations Overview**

- KPI cards for total incidents, open backlog, high-risk backlog, response SLA, and resolution SLA.
- Line chart of incident volume by month.
- Bar chart of incidents by risk category.
- Bar chart of open cases by initial severity.

![Safety operations overview](screenshots/safety-operations-overview.png)

**Page 2: Enforcement & Appeals**

- KPI cards for actual enforcement decisions, appeals submitted, appeal overturn rate, and recurrence rate.
- Bar charts comparing action types, appeal overturn rates, and 30-day recurrence.
- Exclude No Action from the enforcement actions comparison.
- Add a methodology note explaining that recurrence is descriptive, not causal.

![Enforcement and appeals](screenshots/enforcement-appeals.png)

To test the report, select the Warning bar on the enforcement page. The four cards should change to 893 decisions, 55 appeals, 12.73% overturn, and 9.29% recurrence. Clear the selection and check that the original totals return.

## 7. Problems I faced and how I solved them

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

### Visual: how I resolved the Power BI connection blocker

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

## 8. What were the results, and what do they mean?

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

## 9. Share the project and clean up the cloud resources

For a student portfolio, take clean screenshots of both report pages, include the reproducible SQL, Python scripts, synthetic data, architecture and methodology, and link the screenshots from your README. This repository is designed to be understandable even without access to the private Power BI report. GitHub's web interface can be used to [upload files or folders](https://docs.github.com/en/repositories/working-with-files/managing-files/adding-a-file-to-a-repository).

Before making a repository public, review every file for credentials, private IP addresses, account or subscription details, and personal information. Do not publish a live database connection or a school-account SharePoint link. The data generated here is fictional.

When the cloud database is no longer needed, save the seed SQL, validated exports, report evidence, and scripts before removing the project's Azure resources. Delete only the dedicated project resource group if everything inside it belongs to the project and you are certain you no longer need the deployed database. Deletion removes the cloud server and data; recreating it requires redeployment. You do not need to cancel an entire student subscription for a completed project. A stopped Azure MySQL server may restart after 30 days, and storage remains allocated; see [Azure MySQL stop/start guidance](https://learn.microsoft.com/en-us/azure/mysql/flexible-server/how-to-stop-start-server-portal). Review cost usage and confirm resource deletion in your portal.

## 10. What I learned

This project helped me understand that responsible AI is not only about creating an intelligent model. It also requires processes for identifying risks, reviewing cases, making consistent decisions, measuring performance, protecting data, and tracking outcomes.

From a technical perspective, I learned to design a relational database, configure cloud connectivity, generate and validate synthetic data, use SQL analytics, and build an interactive Power BI report.

From a project management perspective, I learned how to define scope and success criteria, choose tools based on constraints, document architecture decisions, handle blockers, manage costs, coordinate the logic between data and reporting, and translate findings into actionable priorities.

The goal was not to build a production AI safety system. It was to take a business question from my AI strategy studies and transform it into a working, documented, and reproducible technical project.

---

**Explore next:** [Project README](../README.md) · [Architecture overview](architecture-overview.md) · [Power BI model guide](powerbi-model.md) · [Executive case study](executive-case-study.md)
