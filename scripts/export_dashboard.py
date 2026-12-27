"""Export the aggregated numbers behind docs/index.html (no lead-level rows leave the warehouse).

Run after `bootstrap_channels.py` and `score_leads.py`:  .venv/bin/python scripts/export_dashboard.py
Writes docs/dashboard_data.js.
"""
import json
from pathlib import Path

import duckdb
import numpy as np

ROOT = Path(__file__).resolve().parent.parent
rng = np.random.default_rng(42)
con = duckdb.connect(str(ROOT / "warehouse.duckdb"), read_only=True)
rows = con.sql("""
    select lead_source, strftime(contact_month, '%Y-%m') as month,
           count(*) as leads, count(*) filter (where is_won) as wins
    from fct_leads
    where first_contact_date >= date '2018-01-01'
    group by 1, 2 order by 1, 2
""").fetchall()
close = dict(con.sql("""
    select lead_source, median(days_to_close) from fct_leads
    where first_contact_date >= date '2018-01-01' and is_won group by 1
""").fetchall())


def cell(leads, wins):
    # Resampling n yes/no outcomes with replacement is the same as drawing Binomial(n, rate).
    lo, hi = np.percentile(rng.binomial(leads, wins / leads, 200_000) / leads, [2.5, 97.5])
    return {"leads": leads, "wins": wins, "lo": round(float(lo), 4), "hi": round(float(hi), 4)}


# Use the published five-month intervals where they exist, so the dashboard and memo always agree.
published = json.loads((ROOT / "docs" / "channel_ci.json").read_text())

months = sorted({r[1] for r in rows})
data = {}
for src in sorted({r[0] for r in rows}):
    by_month = {m: (n, w) for s, m, n, w in rows if s == src}
    data[src] = {m: cell(*by_month[m]) for m in by_month}
    data[src]["all"] = cell(sum(v[0] for v in by_month.values()), sum(v[1] for v in by_month.values()))
    if src in published:
        data[src]["all"]["lo"], data[src]["all"]["hi"] = published[src]
    data[src]["all"]["median_days"] = close.get(src)

payload = {"months": months, "channels": data,
           "scoring": json.loads((ROOT / "docs" / "lead_scoring.json").read_text())}
(ROOT / "docs" / "dashboard_data.js").write_text("window.OLIST = " + json.dumps(payload) + ";\n")
print("wrote docs/dashboard_data.js:", len(data), "channels,", len(months), "months")
