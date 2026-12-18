"""Tests for the SmartBiz Flask backend. They run without API keys or a database."""

import pytest

from data.sample_supplier_data import SAMPLE_SUPPLIER_DATA
from services.bi_service import _generate_fallback_products
from services.pitch_deck_service import create_bank_loan_pdf, create_pitch_deck


# ---------- Industry code to category ----------

@pytest.mark.parametrize(
    "code, expected",
    [
        ("311811", "Food & Beverages"),  # bakeries
        ("315250", "Clothing & Textiles"),
        ("325620", "Health & Beauty"),  # soaps and cosmetics
        ("334413", "Electronics"),
        ("339910", "Handicrafts"),
        ("111140", "Agriculture"),
        ("326111", "Industrial"),
        ("488510", "Services"),
        ("", "Other"),
        ("abc", "Other"),
    ],
)
def test_naics_codes_map_to_categories(app_module, code, expected):
    assert app_module.map_naics_to_category(code) == expected


# ---------- Sample data ----------

def test_sample_suppliers_are_canadian_and_fictional():
    records = SAMPLE_SUPPLIER_DATA["records"]
    assert len(records) >= 10
    for record in records:
        assert record["EnterpriseName"]
        assert record["IndustryCode"].isdigit()
        assert record["contact_email"].endswith("@example.com")


# ---------- API routes ----------

def test_supplier_listings_endpoint(client):
    response = client.get("/api/marketplace/gov-listings")
    assert response.status_code == 200
    listings = response.get_json()
    assert isinstance(listings, list) and listings
    first = listings[0]
    for key in ("title", "category", "location"):
        assert key in first


def test_pitch_deck_requires_a_plan(client):
    response = client.post("/api/generate-pitch-deck", json={})
    assert response.status_code == 400


def test_market_trends_returns_data(client, monkeypatch, app_module):
    monkeypatch.setattr(app_module, "get_market_trends", lambda city: {"city": city, "trends": []})
    response = client.get("/api/market-trends?city=Winnipeg")
    assert response.status_code == 200
    assert response.get_json()["data"]["city"] == "Winnipeg"


# ---------- Business logic ----------

@pytest.mark.parametrize("business", ["Downtown Coffee Cafe", "Sourdough Bakery", "Food Truck", "Hair Salon"])
def test_fallback_products_have_positive_prices(business):
    result = _generate_fallback_products(business)
    products = result.get("products", [])
    assert len(products) >= 3
    assert all(p["avg_selling_price"] > 0 and p["name"] for p in products)


SAMPLE_PLAN = {
    "idea": {"name": "Prairie Candle Co", "description": "Hand-poured soy candles", "investmentRange": "$5,000 - $8,000"},
    "rawMaterials": [{"name": "Soy wax", "estimatedCost": "$6-12/kg"}],
    "workforce": [],
    "location": {},
    "pricing": {},
    "marketing": {},
    "growth": {},
}


def test_pitch_deck_and_loan_pdf_are_valid_files():
    pptx = create_pitch_deck(SAMPLE_PLAN)
    pdf = create_bank_loan_pdf(SAMPLE_PLAN)
    assert pptx[:2] == b"PK"  # .pptx files are zip archives
    assert pdf[:4] == b"%PDF"


@pytest.mark.parametrize("as_text", [False, True])
def test_agent_keeps_conversation_state(client, as_text):
    """The chat must move to the next step whether state arrives as an object or as JSON text."""
    import json

    state = {"step_index": 1, "answers": {"ASK_IDEA": "a bakery"}}
    res = client.post(
        "/api/smartbiz-agent",
        json={"message": "$20,000", "state": json.dumps(state) if as_text else state},
    )
    assert res.status_code == 200
    out = res.get_json()["state"]
    assert out["step_index"] == 2
    assert out["answers"]["ASK_IDEA"] == "a bakery"
