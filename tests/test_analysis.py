"""Checks that the numbers agree with the raw files. Needs the data folder."""

import sys
from pathlib import Path

import pandas as pd
import pytest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))
import analysis  # noqa: E402


@pytest.fixture(scope="module")
def con():
    return analysis.connect()


@pytest.fixture(scope="module")
def results(con):
    return analysis.run_all(con)


@pytest.fixture(scope="module")
def delivered():
    o = pd.read_csv(ROOT / "data" / "olist_orders_dataset.csv", parse_dates=[3, 6, 7])
    return o[(o.order_status == "delivered") & o.order_delivered_customer_date.notna()]


def test_one_row_per_delivered_order(con, delivered):
    rows, unique = con.execute("SELECT COUNT(*), COUNT(DISTINCT order_id) FROM order_facts").fetchone()
    assert rows == unique == len(delivered)


def test_item_value_matches_raw_items(results, delivered):
    items = pd.read_csv(ROOT / "data" / "olist_order_items_dataset.csv")
    expected = items[items.order_id.isin(delivered.order_id)].price.sum()
    assert results["overview"].item_value[0] == pytest.approx(expected)


def test_late_rate_matches_pandas(results, delivered):
    late = delivered.order_delivered_customer_date.dt.normalize() > delivered.order_estimated_delivery_date.dt.normalize()
    assert results["overview"].late_rate[0] == pytest.approx(late.mean())


def test_shares_are_consistent(results):
    assert results["delay_source"].share.sum() == pytest.approx(1)
    top = results["seller_concentration"].iloc[0]
    assert 0 < top.top_10pct_share < top.top_20pct_share < 1


def test_state_months_add_up(con, results):
    expected = con.execute("SELECT COUNT(*) FROM order_facts WHERE purchase_month >= DATE '2017-01-01'").fetchone()[0]
    assert results["state_month"].orders.sum() == expected


def test_avoidable_reviews_are_within_late_reviews(results):
    o = results["opportunity"].iloc[0]
    assert 0 < o.avoidable_low_reviews < o.low_reviews_on_late_orders < o.low_reviews
