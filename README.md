# Marketplace performance analysis

Why do marketplace customers leave poor reviews, and what should the business fix first? I used SQL on 96,470 delivered orders from Olist, a Brazilian marketplace.

**[Open the dashboard](https://subhamgiri2305.github.io/marketplace-performance-analysis/)** · [Read the notebook](notebooks/analysis.ipynb)

![Dashboard](docs/dashboard.png)

## What I found

- **Late orders are few but costly.** They are 6.8% of orders and 33% of all 1 and 2 star reviews.
- **Three days is the tipping point.** Low reviews go from 9% for on-time orders to 32% at 1–3 days late and 68% at 4–7 days late.
- **Sellers are not the main cause.** 72% of late orders were handed to the carrier on time.
- **Bahia and Rio de Janeiro need attention first.** About 12% of their orders arrive late, against 4.5% in São Paulo.
- **Retention is a separate problem.** Only about 3% of customers return within 180 days, and a late first order makes no clear difference.

## What I would do

1. Work with delivery partners on routes to Rio de Janeiro and Bahia.
2. Add capacity, or promise later dates, before peak months.
3. Contact the few regular sellers (50+ orders) who often miss their handover deadline.

If late orders were reviewed like on-time ones in the same state, there would be up to 3,369 fewer low reviews (28%). This is an upper limit, because the analysis shows a link and does not prove cause.

## How it works

| Step | Where |
| --- | --- |
| Build one clean row per order | [`sql/01_order_facts.sql`](sql/01_order_facts.sql) |
| Answer one question per file | [`sql/`](sql) |
| Run the SQL and save the results | [`src/analysis.py`](src/analysis.py) |
| Test the reasoning | [`notebooks/analysis.ipynb`](notebooks/analysis.ipynb) |
| Show the results | [`docs/`](docs) |

The SQL uses joins, CTEs, window functions and cohort logic. It runs on [DuckDB](https://duckdb.org), which needs no server.

## Run it

You need Python 3.11 or newer.

```bash
pip install -r requirements.txt
python src/download_data.py
python src/analysis.py
python -m pytest
```

Then open `docs/index.html`. To use Power BI or Excel instead, import the CSV files in [`outputs/`](outputs).

## Limits

- The data covers 2016 to 2018 and one country, so the numbers do not describe Indian marketplaces. The method carries over.
- Orders with several sellers are left out when tracing where a delay started.
- Reviews are missing for a small share of orders, which are excluded from review rates.

## Data and licence

The data comes from [Olist's own repository](https://github.com/olist/work-at-olist-data) under the MIT licence. It is downloaded by the script and not stored here. Customer and seller IDs are anonymous. My code is also under the MIT licence.

An independent project by Subham Giri: [LinkedIn](https://www.linkedin.com/in/subham-giri-676722287) | [GitHub](https://github.com/subhamgiri2305)
