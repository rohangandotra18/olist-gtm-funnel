"""Win rate by lead source (2018 MQLs) with 95% bootstrap intervals -> docs/win_rate_by_channel.png.

Emphasis chart: social in the accent hue, other channels in context gray.
Run after `dbt build`:  .venv/bin/python scripts/plot_win_rates.py
"""
from pathlib import Path

import duckdb
import matplotlib
import numpy as np

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
B, SEED, MIN_LEADS = 10_000, 42, 300
SURFACE, INK, INK_2, GRID = "#fcfcfb", "#0b0b0b", "#52514e", "#e4e3df"
ACCENT, CONTEXT = "#2a78d6", "#8f8e89"
HIGHLIGHT = "social"

rng = np.random.default_rng(SEED)
con = duckdb.connect(str(ROOT / "warehouse.duckdb"), read_only=True)
rows = con.sql("""
    select lead_source, list(is_won::int)
    from fct_leads where first_contact_date >= date '2018-01-01'
    group by 1 having count(*) >= $n
""", params={"n": MIN_LEADS}).fetchall()

stats = []
for src, won in rows:
    x = np.array(won, dtype=float)
    boot = x[rng.integers(0, len(x), size=(B, len(x)))].mean(axis=1)
    lo, hi = np.percentile(boot, [2.5, 97.5])
    stats.append((src, x.mean(), lo, hi, len(x)))
stats.sort(key=lambda r: r[1])

fig, ax = plt.subplots(figsize=(7.2, 3.4), dpi=200)
fig.patch.set_facecolor(SURFACE)
ax.set_facecolor(SURFACE)
for i, (src, p, lo, hi, n) in enumerate(stats):
    c = ACCENT if src == HIGHLIGHT else CONTEXT
    ax.plot([lo * 100, hi * 100], [i, i], color=c, lw=2, solid_capstyle="round", zorder=2)
    ax.scatter([p * 100], [i], s=64, color=c, edgecolor=SURFACE, linewidth=2, zorder=3)
    ax.text(hi * 100 + 0.6, i, f"{p:.1%}", va="center", fontsize=9,
            color=INK if src == HIGHLIGHT else INK_2,
            fontweight="bold" if src == HIGHLIGHT else "normal")
ax.set_yticks(range(len(stats)))
ax.set_yticklabels([f"{s.replace('_', ' ')}  (n={n:,})" for s, *_, n in stats], fontsize=9, color=INK_2)
for t, (s, *_rest) in zip(ax.get_yticklabels(), stats):
    if s == HIGHLIGHT:
        t.set_color(INK); t.set_fontweight("bold")
ax.set_xlim(0, max(h for *_, h, _ in stats) * 100 + 4)
ax.xaxis.set_major_formatter(matplotlib.ticker.PercentFormatter(decimals=0))
ax.tick_params(axis="x", colors=INK_2, labelsize=8, length=0)
ax.tick_params(axis="y", length=0)
ax.grid(axis="x", color=GRID, lw=0.8, zorder=0)
for sp in ax.spines.values():
    sp.set_visible(False)
fig.text(0.02, 0.955, "Social leads close at less than half the search rate", ha="left",
         fontsize=11.5, fontweight="bold", color=INK)
fig.text(0.02, 0.89, "Share of 2018 MQLs that became won deals, with 95% bootstrap intervals",
         ha="left", fontsize=9, color=INK_2)
fig.text(0.02, 0.01, "Source: Olist marketing funnel (Kaggle). Channels with 300+ 2018 MQLs.",
         fontsize=7, color=INK_2)
fig.tight_layout(rect=(0, 0.04, 1, 0.86))
out = ROOT / "docs" / "win_rate_by_channel.png"
fig.savefig(out, facecolor=SURFACE)
print("wrote", out.relative_to(ROOT))
