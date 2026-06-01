"""
CompanyLens Service — Fetches real verified Canadian company data
from the CompanyLens API (https://api.companylens.io).

Used to power the supplier & exporter discovery tabs with real,
government-registry-verified Canadian businesses.
"""

import os
import re
import logging
import requests

logger = logging.getLogger(__name__)

COMPANYLENS_BASE = "https://api.companylens.io/v1"


def _get_headers() -> dict:
    api_key = os.getenv("COMPANYLENS_API_KEY")
    if not api_key:
        logger.warning("[CompanyLens] COMPANYLENS_API_KEY not set in environment")
        return {}
    return {"Authorization": f"Bearer {api_key}"}


def _parse_city_from_address(address: str) -> str:
    """Extract city from a Canadian address string like '123 Main St, Winnipeg, MB, R3C 1A5'."""
    if not address:
        return ""
    parts = [p.strip() for p in address.split(",")]
    # Address usually: street, city, province postal — city is second-to-last or third from end
    if len(parts) >= 3:
        return parts[-3] if len(parts) >= 3 else parts[0]
    return parts[0] if parts else ""


def search_companies(query: str, jurisdiction: str = "canada", limit: int = 10) -> list:
    """
    Search CompanyLens for real Canadian companies.
    Returns list of company dicts with: name, number, status, address, jurisdiction.
    """
    headers = _get_headers()
    if not headers:
        return []

    try:
        params = {
            "q": query,
            "jurisdiction": jurisdiction,
            "searchMode": "fuzzy",
            "limit": limit,
        }
        resp = requests.get(
            f"{COMPANYLENS_BASE}/companies/search",
            params=params,
            headers=headers,
            timeout=8,
        )

        if resp.status_code == 429:
            logger.warning("[CompanyLens] Rate limit hit — daily quota reached")
            return []
        if resp.status_code != 200:
            logger.error(f"[CompanyLens] API error {resp.status_code}: {resp.text[:200]}")
            return []

        data = resp.json().get("data", [])
        logger.info(f"[CompanyLens] Found {len(data)} companies for query '{query}'")
        return data

    except Exception as e:
        logger.error(f"[CompanyLens] Request failed: {e}")
        return []


def get_suppliers_for_product(product_name: str, business_type: str, city: str = "Winnipeg") -> list:
    """
    Search CompanyLens for real Canadian companies relevant to the given product/business.
    Returns a cleaned list of company dicts ready for AI enrichment.

    Strategy: try multiple search queries (specific → general) to maximize results.
    """
    headers = _get_headers()
    if not headers:
        return []

    # Build 2-3 progressively broader queries
    queries = []

    # Strip generic words to get the core product keyword
    core = re.sub(r'\b(the|and|or|of|for|with|in|a|an)\b', '', product_name, flags=re.IGNORECASE).strip()

    queries.append(f"{core} canada")
    queries.append(f"{business_type}")

    seen_numbers = set()
    results = []

    for q in queries:
        if len(results) >= 8:
            break
        companies = search_companies(q, jurisdiction="canada", limit=8)
        for c in companies:
            num = c.get("number", "")
            if num and num not in seen_numbers and c.get("status") in ("active", "Active"):
                seen_numbers.add(num)
                results.append(c)

    return results[:8]


def format_for_supplier_prompt(companies: list) -> str:
    """
    Format CompanyLens company data into a structured block to inject into the AI prompt,
    so AI generates supplier details (MOQ, pricing, delivery) for REAL verified companies.
    """
    if not companies:
        return ""

    lines = [
        "\n\nCRITICAL — REAL VERIFIED CANADIAN COMPANIES FROM OFFICIAL REGISTRY (CompanyLens / Corporations Canada):",
        "You MUST use these exact company names and addresses. DO NOT invent other companies.",
        "Generate supplier-specific details (MOQ, pricing, delivery, pros/cons) for EACH of these real companies.\n",
    ]

    for i, c in enumerate(companies, 1):
        name = c.get("name", "Unknown")
        address = c.get("address", "Canada")
        city = _parse_city_from_address(address)
        reg_num = c.get("number", "")
        status = c.get("status", "active")
        company_type = c.get("type", "")
        inc_date = c.get("incorporatedDate", "")[:4] if c.get("incorporatedDate") else ""

        lines.append(
            f"{i}. Company Name: {name}\n"
            f"   Registered Address: {address}\n"
            f"   City: {city or 'Canada'}\n"
            f"   Registration #: {reg_num} (Corporations Canada — officially verified)\n"
            f"   Status: {status} | Type: {company_type} | Est: {inc_date}"
        )

    lines.append(
        "\nFor EACH company above, generate realistic supplier entry with:"
        "\n- moq: realistic minimum order for this type of company"
        "\n- approx_cost: realistic CAD price range for the product"
        "\n- delivery_time: realistic Canadian delivery time"
        "\n- payment_terms: realistic payment terms"
        "\n- pros/cons: based on company size/type"
        "\n- Set verified: true for all (they are from official Canadian registry)"
        "\n- Set phone/email/website to null (use official registry data only)"
    )

    return "\n".join(lines)


def get_exporters_for_product(product_name: str) -> list:
    """
    Search CompanyLens for real Canadian exporter companies for the given product.
    Tries both federal Canada and Quebec registries.
    """
    headers = _get_headers()
    if not headers:
        return []

    core = re.sub(r'\b(the|and|or|of|for|with|in|a|an)\b', '', product_name, flags=re.IGNORECASE).strip()

    seen_numbers = set()
    results = []

    # Search federal Canada registry
    for q in [f"{core} export", f"{core} international", core]:
        if len(results) >= 6:
            break
        companies = search_companies(q, jurisdiction="canada", limit=6)
        for c in companies:
            num = c.get("number", "")
            if num and num not in seen_numbers and c.get("status") in ("active", "Active"):
                seen_numbers.add(num)
                results.append(c)

    return results[:6]
