"""Read-only export of the two validated Azure MySQL analytics views."""
import csv
import os
import shutil
import re
import subprocess
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

MYSQL = os.environ.get("MYSQL_CLIENT") or shutil.which("mysql")
CA = Path(os.environ.get("AZURE_MYSQL_CA", Path.home() / ".azure-mysql" / "azure-ca.pem")).expanduser()
PROJECT = Path(__file__).resolve().parents[1]
DEST = PROJECT / "data/powerbi"
EXPORTS = [
    ("vw_incident_snapshot", "incident_id", 5000),
    ("vw_enforcement_snapshot", "action_id", 4845),
]
NIL = "{http://www.w3.org/2001/XMLSchema-instance}nil"


def parse_results(xml_text):
    # mysql --xml emits a resultset element for each SELECT.
    xml_text = re.sub(r"<\?xml\s+[^?]*\?>", "", xml_text)
    root = ET.fromstring("<exports>" + xml_text + "</exports>")
    resultsets = root.findall("resultset")
    if len(resultsets) != len(EXPORTS):
        raise ValueError("Expected two result sets.")
    datasets = {}
    for (name, key, expected), result in zip(EXPORTS, resultsets):
        rows = result.findall("row")
        if len(rows) != expected:
            raise ValueError(f"{name}: expected {expected}, received {len(rows)}")
        columns = [f.get("name") for f in rows[0].findall("field")]
        if len(columns) != len(set(columns)) or key not in columns:
            raise ValueError(f"{name}: invalid columns")
        records = []
        for row in rows:
            fields = row.findall("field")
            if [f.get("name") for f in fields] != columns:
                raise ValueError(f"{name}: inconsistent columns")
            records.append({
                f.get("name"): None if f.get(NIL) == "true" else (f.text or "")
                for f in fields
            })
        ids = {r[key] for r in records}
        if len(ids) != expected or None in ids or "" in ids:
            raise ValueError(f"{name}: missing or duplicate keys")
        if any(r["is_synthetic"] != "1" for r in records):
            raise ValueError(f"{name}: unexpected non-synthetic row")
        datasets[name] = (columns, records)
    incident_ids = {r["incident_id"] for r in datasets["vw_incident_snapshot"][1]}
    if any(r["incident_id"] not in incident_ids for r in datasets["vw_enforcement_snapshot"][1]):
        raise ValueError("Enforcement decisions contain unknown incident IDs")
    return datasets


def main():
    host = os.environ.get("AZURE_MYSQL_HOST")
    reader = os.environ.get("AZURE_MYSQL_USER", "pbi_reader")
    if not host:
        sys.exit("Set AZURE_MYSQL_HOST to your permitted MySQL server hostname.")
    if not MYSQL:
        sys.exit("Set MYSQL_CLIENT to the path of your installed MySQL client.")
    if not CA.is_file():
        sys.exit("Set AZURE_MYSQL_CA to your trusted CA bundle.")
    print("Enter your saved read-only database password (typing will be invisible).", flush=True)
    sql = (
        "START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY;"
        "SELECT * FROM vw_incident_snapshot ORDER BY incident_id;"
        "SELECT * FROM vw_enforcement_snapshot ORDER BY action_id;"
        "COMMIT;"
    )
    result = subprocess.run(
        [MYSQL, "--no-defaults", "--no-login-paths",
         "-h", host,
         "-u", reader, "-p", "--ssl-mode=VERIFY_IDENTITY",
         f"--ssl-ca={CA}", "--default-character-set=utf8mb4",
         "--xml", "-D", "ai_safety_analytics", "-e", sql],
        stdout=subprocess.PIPE, text=True, encoding="utf-8",
    )
    if result.returncode:
        sys.exit("Export failed; no new files written.")
    datasets = parse_results(result.stdout)
    DEST.mkdir(parents=True, exist_ok=True)
    for name, (columns, records) in datasets.items():
        path = DEST / f"{name}.csv"
        temporary = path.with_suffix(".csv.tmp")
        with temporary.open("w", encoding="utf-8-sig", newline="") as file:
            writer = csv.DictWriter(file, fieldnames=columns)
            writer.writeheader()
            writer.writerows(records)
        temporary.replace(path)
        print(f"{name}: {len(records):,} rows exported")
    print("PASS: row counts, unique keys, synthetic-only rows and relationship.")
    print(f"Export folder: {DEST}")


if __name__ == "__main__":
    main()
