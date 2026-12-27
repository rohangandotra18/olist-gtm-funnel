"""Write small made-up CSVs with the same columns as the Kaggle files, so CI can run without them.

Usage:  python scripts/make_test_data.py <folder>
"""
import csv
import random
import sys
from datetime import datetime, timedelta
from pathlib import Path

out = Path(sys.argv[1])
out.mkdir(parents=True, exist_ok=True)
r = random.Random(7)
RATES = {"organic_search": .3, "paid_search": .3, "social": .15, "direct_traffic": .3, "": .4}

mqls, deals, orders, items = [], [], [], []
for i in range(3000):
    src = r.choice(list(RATES))
    first = datetime(2017, 12, 1) + timedelta(days=r.randrange(180))
    mqls.append([f"m{i}", first.date(), f"p{r.randrange(12)}", src])
    if r.random() < RATES[src]:
        won = first + timedelta(days=r.randrange(1, 60), hours=9)
        deals.append([f"m{i}", f"s{i}", f"sdr{i % 5}", f"sr{i % 4}", won, "pet", "online_medium", "cat",
                      "", "", "", "reseller", "", 0.0])
        for k in range(r.randrange(3)):
            oid = f"o{i}_{k}"
            orders.append([oid, f"c{i}", "delivered", won + timedelta(days=r.randrange(1, 200))])
            items.append([oid, 1, "prod", f"s{i}", round(r.uniform(10, 300), 2), 9.9])
orders.append(["o_last", "c_last", "canceled", datetime(2019, 3, 1)])
items.append(["o_last", 1, "prod", "s_other", 10.0, 1.0])

FILES = {
    "olist_marketing_qualified_leads_dataset": (["mql_id", "first_contact_date", "landing_page_id", "origin"], mqls),
    "olist_closed_deals_dataset": (["mql_id", "seller_id", "sdr_id", "sr_id", "won_date", "business_segment",
        "lead_type", "lead_behaviour_profile", "has_company", "has_gtin", "average_stock", "business_type",
        "declared_product_catalog_size", "declared_monthly_revenue"], deals),
    "olist_orders_dataset": (["order_id", "customer_id", "order_status", "order_purchase_timestamp"], orders),
    "olist_order_items_dataset": (["order_id", "order_item_id", "product_id", "seller_id", "price", "freight_value"], items),
}
for name, (head, body) in FILES.items():
    with open(out / f"{name}.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(head)
        w.writerows(body)
print(f"wrote {len(mqls)} leads and {len(deals)} deals to {out}")
