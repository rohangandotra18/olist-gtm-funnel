# Olist GTM Funnel: which lead sources turn into revenue?

[![dbt build](https://github.com/rohangandotra18/olist-gtm-funnel/actions/workflows/ci.yml/badge.svg)](https://github.com/rohangandotra18/olist-gtm-funnel/actions/workflows/ci.yml)

**[Interactive dashboard](https://rohangandotra18.github.io/olist-gtm-funnel/)** · **[One-page memo](docs/memo.md)** · **[Lead scoring](docs/lead_scoring.md)**

Olist, a Brazilian online marketplace, signs up sellers through marketing leads. This project follows
~8,000 of those leads to won deals, then to what each seller sold in the next 180 days.

**The answer:** social leads win 6.3% of the time, against 14.7% for organic search. That is 16 leads per
win instead of 7. Re-qualify social leads before they reach the sales team, and start recording the source of
every lead: 1 in 7 has none, and that group wins most often (21%).

![Win rate by channel](docs/win_rate_by_channel.png)

**Stack:** SQL, dbt, DuckDB, Python (NumPy, scikit-learn), GitHub Actions, and a plain HTML/JavaScript dashboard

## Pipeline

```
Kaggle CSVs ──► staging (clean, typed) ──► int_seller_revenue ──► marts
                stg_mqls                   (post-close GMV,          fct_leads (1 row / MQL)
                stg_closed_deals            censoring flags)         mart_funnel_by_source
                stg_orders                                           mart_funnel_by_month
                stg_order_items                                      mart_rep_performance
```

## Run it

```bash
python3 -m venv .venv && source .venv/bin/activate
pip install certifi
export SSL_CERT_FILE=$(python -c "import certifi; print(certifi.where())")  # python.org Python lacks CA certs
pip install -r requirements.txt
./scripts/download_data.sh        # needs ~/.kaggle/kaggle.json
dbt build --profiles-dir .        # builds models + runs tests into warehouse.duckdb
python scripts/bootstrap_channels.py && python scripts/plot_win_rates.py
python scripts/score_leads.py && python scripts/export_dashboard.py   # then open docs/index.html
```

No Kaggle account? `python scripts/make_test_data.py data/ci` writes made-up files with the same columns, then
`dbt build --profiles-dir . --vars '{raw_dir: data/ci}'`. That is what CI runs on every push.

Explore the result:
```bash
duckdb warehouse.duckdb "select * from mart_funnel_by_source"
```

## Data caveats (handled in the models)
- `olist_closed_deals_dataset` contains **only won deals**, so lost leads have no rep attached.
- Order data ends around Oct 2018. Deals won late in the period have less post-close history,
  so revenue metrics use only deals with a full 180-day window (`has_full_window`).
- Won-deal records start in Dec 2017, so 2017 lead cohorts show win rates of 1–5% against 13–15% in 2018.
  That is a data-coverage gap, not a real change; compare channels on 2018 cohorts.
- Activation (first sale) is also censored, so it is measured only on full-window deals (`activated_in_window`).
- Post-close GMV is extremely skewed: the median won deal sold R$0 in 180 days, and the top deal sold R$107K.
  Channel scorecards report the median and the top seller's share alongside the mean.
- `days_to_close < 0` rows are flagged by a warning test rather than silently dropped (1 row).

## Findings so far
95% bootstrap intervals in [docs/channel_ci.md](docs/channel_ci.md) (`scripts/bootstrap_channels.py`).

- **Social is the clear underperformer.** It brings 17% of all MQLs but wins 6.3% of 2018 leads,
  against 14.7% for organic search (difference −8.4 pts, CI −10.6 to −6.2). Expected 180-day GMV
  per social lead is R$42, against R$126 for organic (difference CI −R$190 to −R$3).
- **Paid and organic search are statistically indistinguishable** on win rate (+0.1 pts) and GMV
  per lead. Paid-search sellers activate more often (59% vs 47%), but the interval just includes
  zero (−0.2 to +24.9 pts), so it is a lead to test, not a finding.
- **Revenue per deal is too skewed to rank channels on.** Interval widths are 2–4× the mean, and
  in the "unknown" channel one seller is 59% of GMV. Win rate is the channel signal that holds up.
- **More social volume did not bring more wins.** Social leads rose from 139 in March to 325 in April, and
  wins stayed at 16.
- **A simple lead score helps, except within social.** Using only source and landing page, the top 20% of
  April-May leads held 38% of the wins (CI 33% to 43%). Within social alone it ranks no better than
  chance (AUC 0.46). Details in [docs/lead_scoring.md](docs/lead_scoring.md).

## Data
[Marketing Funnel by Olist](https://www.kaggle.com/datasets/olistbr/marketing-funnel-olist) and
[Brazilian E-Commerce by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), CC BY-NC-SA 4.0.
