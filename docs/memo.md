# Social leads cost the sales team twice the work per deal

**To:** Head of Marketing, Head of Sales Ops · **Re:** Olist seller-acquisition funnel, 2018 leads · **From:** Rohan Gandotra

## Recommendation

**Stop sending social leads to SDRs on the same terms as search leads.** Social produced 17.5% of 2018
leads but only 8.5% of won deals. It takes **16 social leads to win one seller, against 7 from search**,
and each social lead is worth about a third as much in early sales. Re-qualify social leads before
handoff, or cut social spend, unless a social lead costs under a third of a search lead.
Second, **fix lead-source tracking**: 1 in 7 leads has no recorded source, and that group converts best.

![Win rate by channel](win_rate_by_channel.png)

## What the data shows

Scope: 5,998 marketing-qualified leads from Jan–May 2018, 781 won, joined to what each signed seller
sold on Olist in the following 180 days. Intervals are 95% bootstrap (10,000 resamples).

| Channel | Share of leads | Win rate | Leads per win | Median days to close | Seller GMV per lead, 180 days |
|---|---:|---:|---:|---:|---:|
| Organic search | 28.9% | 14.7% (13.0–16.4) | 6.8 | 13 | R$126 (63–226) |
| Paid search | 19.7% | 14.8% (12.9–16.8) | 6.8 | 13 | R$185 (94–331) |
| **Social** | **17.5%** | **6.3% (4.9–7.8)** | **15.9** | **23** | **R$42 (11–87)** |
| Unknown source | 14.4% | 21.0% (18.3–23.7) | 4.8 | 9 | R$335 (91–798) |
| Email | 5.8% | 4.0% | 24.8 | 19.5 | too few deals |

1. **Social's gap is real.** Its win rate is 8.4 points below organic search (CI −10.6 to −6.2), and its
   seller GMV per lead is R$84 lower (CI −R$190 to −R$3). Social deals also take 10 more days to close.
2. **What it costs the sales team:** SDRs worked 1,051 social leads for 66 wins. The same effort at the
   search win rate would have produced about 154, so **about 88 more sellers (CI 65–111)**.
   This is an upper bound: more search leads would likely convert somewhat worse than today's.
3. **Paid and organic search perform the same.** Win rates differ by 0.1 points. Paid-search sellers
   start selling more often (59% vs 47% within 180 days), but the interval just includes zero, so it
   is something to test, not grounds to move budget between them.
4. **The best-converting leads are untracked.** "Unknown source" leads win at 21%, the highest of any
   group. Until their source is captured, the best channel can't be identified or scaled.

## Caveats

- **No cost data.** This compares the value of a lead, not return on spend. The break-even is about
  1:3: social is only the better buy if its cost per lead is below a third of organic search's.
- **Revenue is very skewed.** The median won seller sold nothing in 180 days, and single sellers make
  up 30–60% of a channel's GMV. Win rate is the dependable channel signal; GMV figures are directional.
- **Coverage.** Won-deal records start in Dec 2017, so 2017 leads are excluded. Only won deals are
  recorded, so rep-level win rates can't be measured.
- **Correlation, not causation.** Channels differ in who they attract. A holdout test would establish
  whether stricter social qualification loses any deals.

## Next steps

1. Get cost per lead by channel to turn the break-even into an ROI figure.
2. Use a lead score to order the queue. A [first version](lead_scoring.md) puts 38% of wins in the top 20%
   of leads, but it can't separate good social leads from bad ones. Ask social leads one or two more
   questions at capture (company size, product category) and score them again.
3. Make lead source a required field at capture, then re-run this analysis on the "unknown" group.
4. A/B test landing pages for paid search to confirm or rule out its activation edge.

*Method, SQL models and tests: this repo (dbt + DuckDB). Reproduce with `dbt build`, then
`scripts/bootstrap_channels.py` and `scripts/plot_win_rates.py`.*
