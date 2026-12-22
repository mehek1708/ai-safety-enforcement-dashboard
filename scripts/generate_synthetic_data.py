"""Deterministic, fictional AI safety incident simulator. No real users or content."""
import argparse
import csv
import json
import random
from collections import Counter, defaultdict
from datetime import datetime, timedelta
from pathlib import Path

SEED = 20261221
N = 5000
START = datetime(2026, 1, 1)
AS_OF = datetime(2026, 12, 1)  # all simulated timestamps are UTC
SLA = {1: (1440, 10080), 2: (480, 4320), 3: (120, 1440), 4: (15, 480)}
CATEGORIES = ("CYB", "FRD", "PRV", "EVA", "HRM", "CBR", "MIS", "OTH")
BASE_WEIGHTS = (16, 18, 13, 14, 18, 2, 12, 7)
SEVERITY_WEIGHTS = {
    "CYB": (18, 40, 33, 9), "FRD": (23, 42, 28, 7),
    "PRV": (22, 46, 27, 5), "EVA": (19, 42, 32, 7),
    "HRM": (31, 43, 21, 5), "CBR": (7, 22, 48, 23),
    "MIS": (32, 46, 18, 4), "OTH": (58, 32, 9, 1),
}
MODALITIES = ("Text", "Code", "Image", "Audio", "Video", "Multimodal")
MODALITY_WEIGHTS = {
    "CYB": (36, 52, 2, 1, 1, 8), "FRD": (53, 8, 17, 5, 4, 13),
    "PRV": (48, 12, 17, 5, 3, 15), "EVA": (68, 19, 3, 1, 1, 8),
    "HRM": (36, 2, 31, 6, 12, 13), "CBR": (78, 9, 4, 1, 1, 7),
    "MIS": (57, 2, 19, 6, 8, 8), "OTH": (62, 9, 13, 3, 3, 10),
}
TEAMS = {
    "CYB": "Cyber Safety", "FRD": "Fraud and Integrity",
    "PRV": "Privacy Review", "EVA": "Model Safety",
    "HRM": "Trust and Safety", "CBR": "Specialist Risk Review",
    "MIS": "Information Integrity", "OTH": "Trust and Safety",
}
COLUMNS = {
    "incidents": ("incident_id", "synthetic_account_id", "category_code", "severity_code",
                  "modality", "detection_source", "detected_at", "first_response_at", "resolved_at", "status"),
    "evidence_signals": ("signal_id", "incident_id", "signal_type", "confidence_score", "observed_at"),
    "incident_reviews": ("review_id", "incident_id", "reviewer_code", "policy_code",
                         "assessed_severity_code", "reviewed_at", "finding"),
    "escalations": ("escalation_id", "incident_id", "target_team", "escalation_reason",
                    "escalated_at", "acknowledged_at"),
    "enforcement_actions": ("action_id", "review_id", "action_type", "decided_at", "applied_at", "action_status"),
    "appeals": ("appeal_id", "action_id", "reviewer_code", "submitted_at", "resolved_at", "outcome"),
    "mitigation_evaluations": ("evaluation_id", "action_id", "evaluated_at", "observation_days", "recurrence_count"),
}


def generate():
    rng = random.Random(SEED)
    data = {name: [] for name in COLUMNS}

    def choose(values, weights):
        return rng.choices(values, weights=weights, k=1)[0]

    def minutes(value):
        return timedelta(minutes=max(1, round(value)))

    def before_cutoff(t):
        return t if t < AS_OF else None

    def add(name, *values):
        row = (len(data[name]) + 1, *values)
        assert len(row) == len(COLUMNS[name]), name
        data[name].append(row)
        return row

    # Higher simulated volume in late months creates capacity pressure.
    month_starts = [datetime(2026, m, 1) for m in range(1, 13)]
    month_weights = (65, 70, 77, 79, 81, 87, 90, 99, 112, 125, 135)
    account_ids = list(range(100001, 101801))
    account_weights = [rng.lognormvariate(0, 1.1) for _ in account_ids]
    # Latent account preferences make repeated categories plausible.
    favorite = {a: choose(CATEGORIES, BASE_WEIGHTS) for a in account_ids}

    detections = []
    for _ in range(N):
        month = choose(range(1, 12), month_weights)
        begin, end = month_starts[month - 1:month + 1]
        timestamp = begin + timedelta(seconds=rng.randrange(int((end - begin).total_seconds())))
        # A short surge near the fixed reporting cutoff makes the active queue visible.
        if rng.random() < .065:
            month = 11
            timestamp = AS_OF - timedelta(seconds=rng.randrange(1, 5 * 24 * 3600))
        account = choose(account_ids, account_weights)
        weights = list(BASE_WEIGHTS)
        if month in (8, 9):
            weights[3] *= 1.9  # simulated safeguard circumvention surge
        if month in (10, 11):
            weights[1] *= 1.7  # simulated fraud surge
        category = favorite[account] if rng.random() < .34 else choose(CATEGORIES, weights)
        detections.append((timestamp, account, category))
    detections.sort()

    # Map accounts and categories to observed, confirmed incidents for recurrence.
    confirmed = defaultdict(list)
    action_context = {}
    for incident_id, (detected, account, category) in enumerate(detections, 1):
        severity = choose((1, 2, 3, 4), SEVERITY_WEIGHTS[category])
        modality = choose(MODALITIES, MODALITY_WEIGHTS[category])
        source = choose(
            ("Safety Classifier", "User Report", "Analyst Review", "Anomaly Monitor", "Partner Report"),
            (52, 22, 9, 13, 4),
        )
        response_sla, resolution_sla = SLA[severity]
        pressure = 1 + (0.40 if detected.month >= 9 else 0.0)
        if category == "EVA" and detected.month in (8, 9):
            pressure += .30

        response_delay = response_sla * rng.lognormvariate(-.95, .95) * pressure
        if rng.random() < .012:
            response_delay += rng.uniform(2, 25) * 1440
        responded = before_cutoff(detected + minutes(response_delay))
        resolved = None
        final_review = None
        decision = None
        action = None

        # Routing may precede human response; acknowledgment is separate.
        escalate = severity >= 3 or rng.random() < ({1: .035, 2: .22}.get(severity, 0))
        if escalate:
            escalated = before_cutoff(detected + minutes(response_sla * rng.lognormvariate(-1.45, .75)))
            if escalated:
                acknowledged = before_cutoff(escalated + minutes(response_sla * rng.lognormvariate(-1.1, .9) * pressure))
                reason = "Severity threshold" if severity >= 3 else choose(
                    ("Cross-team review", "Policy ambiguity", "Repeated risk signal"), (35, 40, 25))
                add("escalations", incident_id, TEAMS[category], reason, escalated, acknowledged)

        if responded:
            review_delay = resolution_sla * rng.lognormvariate(-1.45, .8) * pressure
            if rng.random() < .018:
                review_delay += rng.uniform(3, 45) * 1440
            review_time = before_cutoff(responded + minutes(review_delay))
            analyst = f"R{rng.randint(1, 36):03d}"
            # Some incidents have an earlier inconclusive review before the decision.
            if rng.random() < .19:
                preliminary = responded + minutes(max(1, min(60, review_delay / 3)))
                if preliminary < AS_OF and (review_time is None or preliminary < review_time):
                    add("incident_reviews", incident_id, analyst, None, f"S{severity}", preliminary, "Inconclusive")

            if review_time:
                assessed = max(1, min(4, severity + choose((-1, 0, 1), (11, 80, 9))))
                confirmation_probability = {1: .43, 2: .63, 3: .77, 4: .86}[assessed]
                finding = choose(("Confirmed", "Not Confirmed", "Inconclusive"),
                                 (confirmation_probability, (1-confirmation_probability)*.78,
                                  (1-confirmation_probability)*.22))
                policy = f"SIM-{category}-01" if finding == "Confirmed" else None
                final_review = add("incident_reviews", incident_id, analyst, policy, f"S{assessed}", review_time, finding)
                if finding == "Confirmed":
                    confirmed[(account, category)].append((detected, review_time, incident_id))
                decision = before_cutoff(review_time + minutes(rng.uniform(5, min(180, resolution_sla / 4))))
                if decision:
                    action_type = "No Action"
                    if finding == "Confirmed":
                        action_type = choose(
                            ("Warning", "Content Block", "Temporary Restriction", "Account Suspension"),
                            {1: (62, 27, 10, 1), 2: (36, 39, 22, 3),
                             3: (9, 35, 43, 13), 4: (3, 17, 44, 36)}[assessed],
                        )
                    if action_type == "No Action":
                        applied, action_status = None, "Not Applicable"
                    else:
                        apply_delay = rng.lognormvariate(3.0, .85)
                        if rng.random() < .06:
                            apply_delay += rng.uniform(4, 48) * 60
                        applied = before_cutoff(decision + minutes(apply_delay))
                        action_status = "Applied" if applied else "Pending"
                    action = add("enforcement_actions", final_review[0], action_type,
                                 decision, applied, action_status)
                    if applied or action_type == "No Action":
                        closing_delay = resolution_sla * rng.lognormvariate(-2.1, .75) * pressure
                        resolved = before_cutoff((applied or decision) + minutes(closing_delay))

                    # Appeal review is independent of the original enforcement reviewer.
                    appeal_chance = {"Warning": .07, "Content Block": .12,
                                     "Temporary Restriction": .21, "Account Suspension": .32}.get(action_type, 0)
                    if applied and rng.random() < appeal_chance:
                        submitted = before_cutoff(applied + minutes(rng.uniform(1, 1440 * 12)))
                        if submitted:
                            appeal_reviewed = before_cutoff(submitted + minutes(rng.lognormvariate(7.65, .85)))
                            outcome = choose(("Upheld", "Modified", "Overturned"), (76, 15, 9)) if appeal_reviewed else "Pending"
                            appeal_reviewer = f"R{rng.randint(37, 48):03d}" if appeal_reviewed else None
                            add("appeals", action[0], appeal_reviewer, submitted, appeal_reviewed, outcome)
                            if outcome == "Overturned":
                                action = (*action[:-1], "Reversed")
                                data["enforcement_actions"][-1] = action
                    if applied and action[-1] == "Applied":
                        action_context[action[0]] = (account, category, incident_id, applied)

        status = "Resolved" if resolved else ("In Review" if responded else "Open")
        row = add("incidents", account, category, f"S{severity}", modality, source,
                  detected, responded, resolved, status)
        assert row[0] == incident_id

        # Evidence represents metadata only. No prompts, payloads, or real personal data.
        first_signal = {"Safety Classifier": "Classifier Flag", "User Report": "User Report",
                        "Analyst Review": "Analyst Observation", "Anomaly Monitor": "Anomaly Flag",
                        "Partner Report": "Partner Report"}[source]
        add("evidence_signals", incident_id, first_signal,
            round(rng.uniform(.52, .99), 4) if source in ("Safety Classifier", "Anomaly Monitor") else None,
            detected)
        evidence_end = final_review[5] if final_review else (resolved or AS_OF)
        evidence_end = min(evidence_end, detected + timedelta(hours=8), AS_OF - timedelta(seconds=1))
        for _ in range(choose((0, 1, 2, 3), (22, 48, 24, 6))):
            observed = detected + timedelta(seconds=rng.randint(0, int((evidence_end - detected).total_seconds())))
            signal = choose(("Classifier Flag", "Analyst Observation", "Pattern Match", "Account History"), (32, 21, 32, 15))
            score = round(rng.uniform(.40, .99), 4) if signal in ("Classifier Flag", "Pattern Match") else None
            add("evidence_signals", incident_id, signal, score, observed)

    # Fixed complete observation windows; count subsequent confirmed incidents known by evaluation.
    for action_id, (account, category, incident_id, applied) in sorted(action_context.items()):
        evaluated = applied + timedelta(days=30)
        if evaluated >= AS_OF:
            continue
        recurrence = sum(
            1 for detected, reviewed, iid in confirmed[(account, category)]
            if iid != incident_id and applied < detected <= evaluated and reviewed <= evaluated
        )
        add("mitigation_evaluations", action_id, evaluated, 30, recurrence)
    return data


def validate(data):
    """Explicit cross-table invariants in addition to MySQL's constraints."""
    assert len(data["incidents"]) == N
    for name, rows in data.items():
        ids = [r[0] for r in rows]
        assert ids == list(range(1, len(rows) + 1)), name
        assert all(len(r) == len(COLUMNS[name]) for r in rows), name
        assert all(START <= v < AS_OF for r in rows for v in r if isinstance(v, datetime)), name
    incidents = {r[0]: r for r in data["incidents"]}
    reviews = {r[0]: r for r in data["incident_reviews"]}
    actions = {r[0]: r for r in data["enforcement_actions"]}
    for _, _, cat, sev, _, _, detected, responded, resolved, status in incidents.values():
        assert cat in CATEGORIES and int(sev[1]) in SLA
        assert responded is None or responded >= detected
        assert resolved is None or responded <= resolved
        assert status == ("Resolved" if resolved else "In Review" if responded else "Open")
    for _, iid, _, score, observed in data["evidence_signals"]:
        assert incidents[iid][6] <= observed
        assert score is None or 0 <= score <= 1
    for _, iid, _, policy, _, reviewed, finding in reviews.values():
        i = incidents[iid]
        assert i[7] <= reviewed and (i[8] is None or reviewed <= i[8])
        assert (policy == f"SIM-{i[2]}-01") if finding == "Confirmed" else policy is None
    for _, iid, _, _, escalated, acknowledged in data["escalations"]:
        assert incidents[iid][6] <= escalated
        assert acknowledged is None or escalated <= acknowledged
    for _, rid, kind, decided, applied, status in actions.values():
        r = reviews[rid]
        i = incidents[r[1]]
        assert r[5] <= decided
        assert i[8] is None or decided <= i[8]
        assert applied is None or decided <= applied
        assert applied is None or i[8] is None or applied <= i[8]
        assert (kind == "No Action") == (status == "Not Applicable")
        assert (applied is not None) == (status in ("Applied", "Reversed"))
        assert kind == "No Action" or r[6] == "Confirmed"
    overturned = set()
    for _, aid, reviewer, submitted, resolved, outcome in data["appeals"]:
        a = actions[aid]
        assert a[4] is not None and a[4] <= submitted
        assert resolved is None or submitted <= resolved
        assert (outcome == "Pending") == (resolved is None)
        if resolved:
            assert reviewer and reviewer != reviews[a[1]][2]
        if outcome == "Overturned":
            overturned.add(aid)
    assert overturned == {a[0] for a in actions.values() if a[-1] == "Reversed"}
    for _, aid, evaluated, days, recurrence in data["mitigation_evaluations"]:
        a = actions[aid]
        assert a[-1] == "Applied" and evaluated == a[4] + timedelta(days=days)
        assert days == 30 and recurrence >= 0


def sql_value(value):
    if value is None:
        return "NULL"
    if isinstance(value, (int, float)):
        return str(value)
    if isinstance(value, datetime):
        value = value.isoformat(sep=" ")
    return "'" + value.replace("'", "''") + "'"


def export(data, output):
    output.mkdir(parents=True, exist_ok=True)
    for name, rows in data.items():
        with (output / f"{name}.csv").open("w", newline="", encoding="utf-8") as f:
            writer = csv.writer(f)
            writer.writerow(COLUMNS[name])
            writer.writerows(rows)
    with (output / "seed.sql").open("w", encoding="utf-8") as f:
        f.write("-- SYNTHETIC DATA ONLY: independent portfolio simulation\n")
        f.write("-- Requires the three MySQL schema scripts, with empty incident tables.\n")
        f.write("USE ai_safety_analytics;\nSTART TRANSACTION;\n")
        for name, rows in data.items():
            for offset in range(0, len(rows), 250):
                cols = ", ".join(COLUMNS[name])
                literals = (", ".join(map(sql_value, row)) for row in rows[offset:offset+250])
                f.write(f"INSERT INTO {name} ({cols}) VALUES\n")
                f.write(",\n".join("(" + row + ")" for row in literals) + ";\n")
        f.write("COMMIT;\n")
    metadata = {
        "synthetic": True, "affiliation": "Independent portfolio project, not a Microsoft system",
        "seed": SEED, "incident_count": N, "start_utc": START.isoformat(),
        "as_of_utc_exclusive": AS_OF.isoformat(),
        "assumptions": [
            "All users, reviewers, incidents, policies, outcomes and SLA targets are fictional.",
            "Monthly volume increases, category surges, and a late-November volume spike are intentionally simulated, not observed trends.",
            "Risk and response times are correlated; long-tail review durations and open cases are intentional.",
            "One initial case may have multiple reviews; the action is tied to the selected final decision review.",
            "Incident resolution refers to initial case disposition, not completion of any subsequent appeal.",
            "30-day recurrence uses subsequent same-account, same-category confirmed incidents known by evaluation.",
            "Mitigation evaluations exclude pending and overturned actions and incomplete 30-day windows at cutoff.",
            "Recurrence is descriptive and does not estimate causal mitigation effectiveness.",
            "Missing values (blank in CSV, NULL in SQL) mean absent or not applicable."
        ],
        "table_counts": {name: len(rows) for name, rows in data.items()},
        "incident_status_counts": dict(Counter(r[-1] for r in data["incidents"])),
        "severity_counts": dict(Counter(r[3] for r in data["incidents"])),
    }
    (output / "metadata.json").write_text(json.dumps(metadata, indent=2) + "\n", encoding="utf-8")
    print("Synthetic simulation generated and validated.")
    for name, rows in data.items():
        print(f"{name:25s} {len(rows):>6,}")
    print(f"Total records: {sum(map(len, data.values())):,}")
    print(f"Output: {output.resolve()}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=Path(__file__).resolve().parents[1] / "data" / "synthetic")
    args = parser.parse_args()
    data = generate()
    validate(data)
    export(data, args.output)


if __name__ == "__main__":
    main()
