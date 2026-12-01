# Olist GTM Funnel: which lead sources turn into revenue?

An analytics-engineering project on Olist's real B2B marketing funnel: ~8,000 marketing-qualified
leads, the sellers that signed, and what those sellers actually sold afterwards.

**Question:** which acquisition channels produce *revenue*, not just closed deals, and where
should the marketing budget move?

**Stack:** DuckDB · dbt · SQL · (dashboard: Looker Studio / Tableau Public / Hex)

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
dbt build                         # builds models + runs tests into warehouse.duckdb
```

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

**One-page memo:** [docs/memo.md](docs/memo.md)

![Win rate by channel](docs/win_rate_by_channel.png)

## Data
[Marketing Funnel by Olist](https://www.kaggle.com/datasets/olistbr/marketing-funnel-olist) and
[Brazilian E-Commerce by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), CC BY-NC-SA 4.0.
