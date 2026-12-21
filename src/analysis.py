"""Run every SQL query, save each result as a CSV and build the dashboard data."""

import json
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parents[1]
SETUP = ["00_load", "01_order_facts"]


def connect(data=ROOT / "data"):
    """Load the raw files and build the order-level table."""
    con = duckdb.connect()
    for name in SETUP:
        con.execute((ROOT / "sql" / f"{name}.sql").read_text().replace("{data}", str(data)))
    return con


def query(con, name):
    """Run one file from the sql folder and return a DataFrame."""
    return con.execute((ROOT / "sql" / f"{name}.sql").read_text()).df()


def run_all(con):
    names = sorted(p.stem for p in (ROOT / "sql").glob("*.sql") if p.stem not in SETUP)
    return {name[3:]: query(con, name) for name in names}


if __name__ == "__main__":
    results = run_all(connect())
    (ROOT / "outputs").mkdir(exist_ok=True)
    for name, table in results.items():
        table.to_csv(ROOT / "outputs" / f"{name}.csv", index=False, float_format="%.4f")
    data = {name: json.loads(t.to_json(orient="records", date_format="iso")) for name, t in results.items()}
    (ROOT / "docs" / "data.js").write_text("window.DATA = " + json.dumps(data, ensure_ascii=False) + ";\n")
    for name in ["overview", "delay_vs_reviews", "delay_source", "seller_concentration", "repeat_purchase", "opportunity", "category"]:
        print(f"\n{name}\n{results[name].to_string(index=False)}")
