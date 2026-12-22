# Power BI semantic model and report

## Import

The Power BI service was used through a browser on macOS. Two validated CSV exports were placed into an Excel workbook as **named Excel tables**, then imported via Power Query. Direct MySQL connectivity was not established; this is a static imported snapshot, not a live connection.

| Excel table | Semantic model table | Rows | Columns |
|---|---|---:|---:|
| vw_incident_snapshot | Incidents | 5,000 | 48 |
| vw_enforcement_snapshot | Enforcement | 4,845 | 46 |

Use the native table objects, not the duplicate worksheet entries. With the CSV files, preserve headers and blanks (null/not applicable); explicitly convert dates, datetimes and numeric fields as follows. Do not copy private SharePoint paths into project documentation.

- Keys, counts, numeric flags and whole-number time measures: Whole number.
- Fields ending in `_date` or `_month`: Date, not Excel serial number.
- Fields ending in `_at` and `snapshot_utc`: Date/time (UTC by project convention).
- Duration fields `response_minutes`, `resolution_minutes`, `backlog_age_hours`, `decision_latency_minutes`, `application_latency_minutes`, and `latest_appeal_turnaround_hours`: Decimal number.
- Codes, names, statuses, types and SLA states: Text.

The active model relationship is **Incidents[incident_id] (1) → Enforcement[incident_id] (*)**, single-directional from Incidents to Enforcement. Although the generated dataset currently has at most one decision per incident, the chosen cardinality accommodates multiple decisions in an extended simulation.

## DAX measures

Create these six measures under Incidents:

```dax
Total Incidents = COUNTROWS(Incidents)

Resolved Incidents =
CALCULATE([Total Incidents], Incidents[incident_status] = "Resolved")

Open Backlog =
CALCULATE([Total Incidents], Incidents[incident_status] <> "Resolved")

High Risk Backlog = SUM(Incidents[high_risk_backlog_flag])

Response SLA % =
DIVIDE(
    CALCULATE([Total Incidents], Incidents[response_sla_state] = "Met"),
    CALCULATE([Total Incidents], Incidents[response_sla_state] IN {"Met", "Breached"})
)

Resolution SLA % =
DIVIDE(
    CALCULATE([Total Incidents], Incidents[resolution_sla_state] = "Met"),
    CALCULATE([Total Incidents], Incidents[resolution_sla_state] IN {"Met", "Breached"})
)
```

Create the following four measures under Enforcement:

```dax
Enforcement Decisions = SUM(Enforcement[enforcement_flag])

Total Appeals = SUM(Enforcement[appeal_count])

Appeal Overturn % =
DIVIDE(SUM(Enforcement[overturned_appeal_count]), SUM(Enforcement[resolved_appeal_count]))

Recurrence 30D % =
DIVIDE(SUM(Enforcement[recurrence_flag]), SUM(Enforcement[evaluated_action_flag]))
```

Format the four percentage measures as percentages with two decimal places. These measures intentionally use completed response/resolution and resolved-appeal denominators; a blank denominator produces blank. As written, the SLA and status measures replace filters on their respective state/status columns, so adding same-column slicers in a future report would require explicitly reviewing filter semantics.

## Report pages

| Page | Visual | Field / measure |
|---|---|---|
| Operations | KPI cards | Total Incidents, Open Backlog, High Risk Backlog, Response SLA %, Resolution SLA % |
| Operations | Line chart | detected_month (date rather than Date Hierarchy), Total Incidents |
| Operations | Bar chart | category_name, Total Incidents |
| Operations | Bar chart | severity_name, Open Backlog |
| Enforcement & Appeals | KPI cards | Enforcement Decisions, Total Appeals, Appeal Overturn %, Recurrence 30D % |
| Enforcement & Appeals | Bar chart | action_type, Enforcement Decisions |
| Enforcement & Appeals | Bar chart | action_type, Appeal Overturn % |
| Enforcement & Appeals | Bar chart | action_type, Recurrence 30D % |

All three enforcement charts focus on the four actual action types (No Action excluded from the volume chart and absent from the rate charts). The report header identifies the synthetic data and simulated reporting period. The enforcement page adds denominator and causal interpretation guidance.

## Reconciliation checklist

| Measure | Expected |
|---|---:|
| Total Incidents | 5,000 |
| Resolved Incidents | 4,794 |
| Open Backlog | 206 |
| High Risk Backlog | 27 |
| Response SLA % | 78.06% |
| Resolution SLA % | 80.50% |
| Enforcement Decisions | 3,089 |
| Total Appeals | 425 |
| Appeal Overturn % | 9.95% |
| Recurrence 30D % | 9.60% |

Check that 5,000 distinct incidents and 4,845 distinct decisions are imported, with detected months from Jan 1 through Nov 1, 2026. Select Warning on the enforcement bar chart: the four cards should show 893 decisions, 55 appeals, 12.73% overturn and 9.29% recurrence. Clear the selection to restore the totals. This check was completed interactively during the project.

## Definitions and caveats

Initial severity defines high/critical backlog and SLA targets in this simulation. Closing an incident is its initial disposition; a subsequent appeal may still be pending. Overturn rate is overturned / resolved appeals. Recurrence rate is actions with confirmed same-account, same-category recurrence / completed eligible 30-day evaluations. Exclude pending/reversed actions and windows incomplete at the cutoff. No metric represents real-world model performance, and none proves that an intervention caused a change in recurrence.
