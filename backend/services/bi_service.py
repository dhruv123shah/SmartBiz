"""
BI Intelligence Service — AI logic for product research, supplier enrichment,
raw material analysis, and food recipe breakdown.
All functions are pure helpers called by bi_routes.py Blueprint.
"""

import json
import time
import logging
import os
import re
import requests
from openai import OpenAI

from services.ai_model import MODEL_NAME, use_low_reasoning
from services.companylens_service import (
    get_suppliers_for_product,
    get_exporters_for_product,
    format_for_supplier_prompt,
    _parse_city_from_address,
)

logger = logging.getLogger(__name__)

# In-process cache — keyed by "endpoint:key", value = (timestamp, data)
_CACHE: dict = {}
CACHE_TTL_SECONDS = 3600  # 1 hour


def _cache_get(key: str):
    entry = _CACHE.get(key)
    if entry and (time.time() - entry[0]) < CACHE_TTL_SECONDS:
        logger.info(f"BI cache HIT for key: {key}")
        return entry[1]
    return None


def _cache_set(key: str, data):
    _CACHE[key] = (time.time(), data)


def _get_ai_client() -> OpenAI:
    """Returns a Groq client (fast, free, OpenAI-compatible)."""
    return use_low_reasoning(OpenAI(
        base_url="https://api.groq.com/openai/v1",
        api_key=os.getenv("GROQ_API_KEY"),
    ))

MODEL = MODEL_NAME

def _call_ai(prompt: str, context: str = "") -> dict:
    """Call AI via Groq (OpenAI-compatible, free llama models)."""
    try:
        client = _get_ai_client()
        messages = []
        if context:
            messages.append({"role": "system", "content": context})
        messages.append({"role": "user", "content": prompt})
        
        response = client.chat.completions.create(
            model=MODEL,
            messages=messages,
            temperature=0.4,
            max_tokens=1800,
        )
        raw = response.choices[0].message.content.strip()
        
        # Extract JSON from response boundaries
        if "```json" in raw:
            raw = raw.split("```json")[1].split("```")[0].strip()
        elif "```" in raw:
            raw = raw.split("```")[1].split("```")[0].strip()
            
        json_match = re.search(r'\{[\s\S]*\}', raw)
        if json_match:
            raw = json_match.group(0)

        return json.loads(raw)
    except Exception as e:
        logger.error(f"BI AI Call failed: {str(e)}")
        import traceback
        traceback.print_exc()
        return {}



# ─────────────────────────────────────────────────────────────────────────────
# 0. BUSINESS-SPECIFIC PRODUCT LIST
# ─────────────────────────────────────────────────────────────────────────────
def get_business_products(business_name: str) -> dict:
    """Generate a list of realistic products for a given business type."""
    cache_key = f"bizproducts:{business_name}"
    cached = _cache_get(cache_key)
    if cached:
        return cached

    prompt = f"""
You are a business consultant. Generate a list of 8-10 specific, realistic products/services that a "{business_name}" business would sell in Winnipeg, Manitoba, Canada.

Important rules:
- Products must be SPECIFIC to this exact business type (not generic software)
- Use real product names that customers would actually buy in Canada
- Include realistic Canadian market prices in CAD ($)
- For food businesses: include actual food items popular in Winnipeg/Canada
- For retail: include actual goods
- For services: include specific service packages priced for the Winnipeg market
- Never include generic tech products unless it's a tech business

Return ONLY valid JSON:
{{
  "products": [
    {{
      "id": "p1",
      "name": "Specific Product Name",
      "description": "One-line description of what this product/service is",
      "avg_selling_price": 25,
      "category": "product category"
    }}
  ]
}}

Business: {business_name}
"""
    result = _call_ai(prompt, "You are a business consultant specializing in Canadian SME markets, specifically Winnipeg, Manitoba.")

    if not result or "products" not in result:
        # Sensible fallback based on business name keywords
        result = _generate_fallback_products(business_name)

    _cache_set(cache_key, result)
    return result


def _generate_fallback_products(business_name: str) -> dict:
    """Generate basic fallback products based on business name keywords."""
    bn = business_name.lower()
    products = []

    if any(k in bn for k in ["tea", "chai", "coffee", "cafe"]):
        items = [("Masala Chai", 15), ("Cutting Chai", 10), ("Special Tea", 25), ("Cold Coffee", 60), ("Lemon Tea", 20)]
    elif any(k in bn for k in ["bakery", "bread", "cake", "sweet", "mithai"]):
        items = [("Fresh Bread Loaf", 35), ("Pav (6 pcs)", 20), ("Birthday Cake", 450), ("Kaju Katli (250g)", 180), ("Gulab Jamun (12 pcs)", 80)]
    elif any(k in bn for k in ["restaurant", "dhaba", "food", "tiffin", "meal"]):
        items = [("Thali (Full)", 120), ("Roti + Sabzi", 60), ("Dal Rice", 80), ("Paneer Dish", 150), ("Biryani Bowl", 130)]
    elif any(k in bn for k in ["cloth", "garment", "fashion", "textile", "saree"]):
        items = [("Cotton T-Shirt", 250), ("Formal Shirt", 450), ("Saree", 800), ("Kurta", 350), ("Jeans", 600)]
    elif any(k in bn for k in ["vegetable", "fruit", "sabzi", "kirana", "grocery"]):
        items = [("Mixed Vegetables (1kg)", 40), ("Tomatoes (1kg)", 35), ("Onions (1kg)", 30), ("Potatoes (1kg)", 25), ("Fresh Fruits Basket", 150)]
    elif any(k in bn for k in ["mobile", "phone", "electronic", "repair"]):
        items = [("Screen Replacement", 800), ("Battery Replacement", 400), ("Phone Cover", 150), ("Charging Cable", 200), ("Earphones", 350)]
    elif any(k in bn for k in ["beauty", "salon", "parlour", "hair"]):
        items = [("Haircut (Men)", 100), ("Haircut (Women)", 250), ("Facial", 400), ("Hair Colour", 600), ("Manicure", 300)]
    elif any(k in bn for k in ["auto", "bike", "vehicle", "service"]):
        items = [("Oil Change", 300), ("Tyre Puncture", 50), ("Engine Wash", 200), ("Brake Service", 500), ("Full Service", 1500)]
    else:
        items = [
            (f"{business_name} Basic Package", 500),
            (f"{business_name} Premium Package", 1200),
            (f"{business_name} Standard Service", 800),
            (f"Custom Order", 1500),
            (f"Monthly Plan", 2000),
        ]

    products = [
        {"id": f"p{i+1}", "name": name, "description": f"Quality {name.lower()} from your {business_name}", "avg_selling_price": price, "category": "general"}
        for i, (name, price) in enumerate(items)
    ]
    return {"products": products, "_fallback": True}


# ─────────────────────────────────────────────────────────────────────────────
# 1. PRODUCT RESEARCH
# ─────────────────────────────────────────────────────────────────────────────
def research_product_intelligence(business_type: str, product_name: str = "") -> dict:
    cache_key = f"product:{business_type}:{product_name}"
    cached = _cache_get(cache_key)
    if cached:
        return cached

    prompt = f"""
You are a market research analyst. Analyze the business/product below for the Winnipeg, Manitoba, Canada market and return a JSON object.

Business Type: {business_type}
Product (if specified): {product_name or "general products in this category"}

Return ONLY valid JSON (all monetary values in CAD $):
{{
  "demand_level": "High|Medium|Low",
  "demand_trend": "Rising|Stable|Declining",
  "profit_margin_estimate": "e.g. 25-40%",
  "investment_range": "e.g. $5,000 - $20,000 CAD",
  "risk_score": 6,
  "top_markets": ["Winnipeg", "Manitoba", "Western Canada"],
  "market_size": "e.g. $500M+ annually in Manitoba",
  "competition_level": "High|Medium|Low",
  "best_season": "e.g. Year-round or October-March",
  "top_products": [
    {{
      "name": "Product Name",
      "country_of_origin": "Canada",
      "global_demand": "High",
      "price_range": "$10-$50 CAD",
      "margin_estimate": "30-45%",
      "investment_range": "$2,000-$8,000 CAD"
    }}
  ]
}}
"""
    result = _call_ai(prompt, "You are a professional market research analyst specializing in the Winnipeg, Manitoba, Canada market.")

    if not result:
        result = {
            "demand_level": "Medium",
            "demand_trend": "Stable",
            "profit_margin_estimate": "20-35%",
            "investment_range": "$5,000 - $20,000 CAD",
            "risk_score": 5,
            "top_markets": ["Winnipeg", "Manitoba"],
            "market_size": "Data unavailable",
            "competition_level": "Medium",
            "best_season": "Year-round",
            "top_products": [],
            "_fallback": True,
        }

    _cache_set(cache_key, result)
    return result


# ─────────────────────────────────────────────────────────────────────────────
# 2. ENRICHED SUPPLIERS
# ─────────────────────────────────────────────────────────────────────────────
def _search_serpapi(query: str):
    api_key = os.getenv("SERPAPI_KEY")
    if not api_key: return []
    try:
        url = "https://serpapi.com/search"
        params = {"engine": "google", "q": query, "api_key": api_key, "gl": "ca", "hl": "en", "num": 5}
        resp = requests.get(url, params=params, timeout=5)
        data = resp.json()
        results = data.get("organic_results", [])
        return [{"title": r.get("title"), "link": r.get("link"), "snippet": r.get("snippet")} for r in results[:5]]
    except Exception as e:
        logger.error(f"SerpApi Error: {e}")
        return []

def get_enriched_suppliers(business_type: str, product_name: str, city: str = "Winnipeg, Manitoba") -> dict:
    cache_key = f"suppliers:{business_type}:{product_name}:{city}"
    cached = _cache_get(cache_key)
    if cached:
        return cached

    location_context = city.strip() if city and city.strip().lower() not in ("winnipeg", "not specified", "") else "Winnipeg, Manitoba"

    # ── Priority 1: CompanyLens — real verified Canadian companies ─────────────
    cl_companies = get_suppliers_for_product(product_name, business_type, city)
    companylens_block = format_for_supplier_prompt(cl_companies) if cl_companies else ""
    logger.info(f"[Suppliers] CompanyLens returned {len(cl_companies)} verified companies")

    prompt = f"""You are a supply chain expert with deep knowledge of the Canadian B2B market, especially Winnipeg and Manitoba.

TASK: Generate a detailed supplier list for:
- Product to source: {product_name}
- Business type: {business_type}
- Buyer location: {location_context}, Canada

RULES:
1. All prices in CAD ($).
2. Set phone/email/website to null unless you are 100% certain of the real value.
3. verified=true only for companies from the official registry block below.
4. For companies NOT in the registry block, set verified=false and use realistic estimates.
5. Include suppliers from Manitoba first, then other Canadian provinces, then USA as last resort.

Return ONLY valid JSON:
{{
  "suppliers": [
    {{
      "name": "Company Name",
      "country": "Canada",
      "city": "City, Province",
      "phone": null,
      "email": null,
      "website": null,
      "registration_number": "Corporations Canada # if from registry, else null",
      "moq": "e.g. 10 units / 5 kg / $100 CAD minimum",
      "approx_cost": "e.g. $12-$18 CAD per kg",
      "rating": 4.2,
      "export_capable": false,
      "supplier_type": "Manufacturer / Distributor / Wholesaler / Online B2B",
      "specialization": "What they supply",
      "delivery_time": "e.g. 3-5 business days",
      "payment_terms": "e.g. Net 30 / COD / Credit card",
      "pros": ["Advantage 1", "Advantage 2"],
      "cons": ["Limitation 1"],
      "verified": true
    }}
  ],
  "alternative_countries": ["USA"],
  "sourcing_tips": "Actionable tip for sourcing {product_name} in {location_context}, Canada."
}}
{companylens_block}

Generate entries for ALL companies listed in the registry block above (verified=true), plus 1-2 additional well-known Canadian distributors if needed (verified=false). Total 5-7 suppliers.
"""

    result = _call_ai(
        prompt,
        "You are a Canadian B2B supply chain intelligence system. Real company names and addresses come from the official Corporations Canada registry via CompanyLens. Generate realistic supplier metrics for each."
    )

    if not result or "suppliers" not in result:
        result = {
            "suppliers": [
                {
                    "name": "Search YellowPages.ca — Winnipeg Wholesale Suppliers",
                    "country": "Canada",
                    "city": "Winnipeg, MB",
                    "email": None,
                    "phone": None,
                    "moq": "Varies by supplier",
                    "approx_cost": "Contact for quote",
                    "rating": 4.0,
                    "export_capable": False,
                    "website": "www.yellowpages.ca",
                    "specialization": f"Find verified local suppliers for '{product_name}' near {location_context}",
                    "delivery_time": "Varies",
                    "payment_terms": "Varies",
                    "pros": ["Canadian-focused", "Verified listings"],
                    "cons": ["Contact seller to confirm availability"],
                    "verified": False,
                    "supplier_type": "Online B2B Directory",
                },
            ],
            "alternative_countries": ["USA"],
            "sourcing_tips": f"Search '{product_name} wholesale Winnipeg' on YellowPages.ca or contact the Winnipeg Chamber of Commerce (winnipegchamber.com). Always get 3 quotes before ordering.",
            "_fallback": True,
        }

    _cache_set(cache_key, result)
    return result



# ─────────────────────────────────────────────────────────────────────────────
# 3. PRODUCT-SPECIFIC RAW MATERIALS
# ─────────────────────────────────────────────────────────────────────────────
def get_product_materials(business_type: str, product_name: str) -> dict:
    cache_key = f"materials:{business_type}:{product_name}"
    cached = _cache_get(cache_key)
    if cached:
        return cached

    prompt = f"""
You are a manufacturing consultant. List the raw materials needed for:

Business Type: {business_type}
Product: {product_name}

Return ONLY valid JSON:
{{
  "materials": [
    {{
      "name": "Material Name",
      "quantity_per_100_units": "2 kg per 100 units",
      "cost_estimate": "$2-$5 CAD per unit/kg",
      "supplier_source": "Local Winnipeg wholesale / Canadian online distributor",
      "storage_requirement": "Cool, dry place, 15-25°C",
      "shelf_life": "6 months",
      "quality_tip": "One-line tip on quality checking"
    }}
  ],
  "total_material_cost_per_100_units": "$200-$500 CAD",
  "critical_material": "Name of the most critical/expensive material"
}}
"""
    result = _call_ai(prompt, "You are a manufacturing and procurement consultant.")

    if not result:
        result = {
            "materials": [],
            "total_material_cost_per_100_units": "Contact local suppliers for pricing",
            "critical_material": "N/A",
            "_fallback": True,
        }

    _cache_set(cache_key, result)
    return result


# ─────────────────────────────────────────────────────────────────────────────
# 4. PROCESS / PRODUCTION BREAKDOWN (ALL BUSINESS TYPES)
# ─────────────────────────────────────────────────────────────────────────────
def get_recipe_breakdown(business_type: str, product_name: str) -> dict:
    cache_key = f"recipe:{business_type}:{product_name}"
    cached = _cache_get(cache_key)
    if cached:
        return cached

    prompt = f"""
You are a business operations consultant. Provide a detailed production/process breakdown for:

Business Type: {business_type}
Product / Service: {product_name}

This could be a food business, retail shop, manufacturing unit, service business, tech product, etc.
Adapt the breakdown accordingly:
- For food: recipe, ingredients, cooking steps
- For manufacturing: raw material processing, assembly steps
- For retail: procurement, quality check, display, sales steps
- For service: service delivery workflow, tools needed, time estimates

Return ONLY valid JSON:
{{
  "is_food_product": true,
  "recipe_name": "Product/Process name",
  "batch_size": "e.g. 100 units / 1 service session / 10 kg batch",
  "prep_time": "e.g. 30 minutes",
  "cook_time": "e.g. 45 minutes (or 'N/A' for non-food)",
  "total_time": "e.g. 75 minutes",
  "yield_ratio": "e.g. 1 kg input = 0.85 kg output (or conversion rate for non-food)",
  "ingredients": [
    {{
      "name": "Input material / resource",
      "quantity": "Amount per batch/session",
      "cost": "$X.XX CAD",
      "source": "Where to get it in Winnipeg/Canada"
    }}
  ],
  "steps": [
    {{
      "step_number": 1,
      "title": "Step title",
      "description": "Clear actionable instruction",
      "duration": "Time estimate",
      "tip": "Pro tip for this step"
    }}
  ],
  "cost_per_unit": "$X.XX CAD (cost to produce/deliver)",
  "selling_price_per_unit": "$X.XX-$Y.XX CAD",
  "profit_per_unit": "$X.XX-$Y.XX CAD",
  "profit_margin": "XX-YY%",
  "quality_checklist": ["Quality check item 1", "Quality check item 2"],
  "packaging_tip": "Tip on packaging, presentation, or delivery"
}}

Always set is_food_product to true so the UI renders the process tab for all business types.
"""
    result = _call_ai(prompt, "You are a professional business operations and production consultant.")

    if not result:
        result = {
            "is_food_product": True,
            "recipe_name": product_name,
            "steps": [],
            "ingredients": [],
            "_fallback": True,
        }

    # Always force is_food_product=True so UI shows the tab for all businesses
    result["is_food_product"] = True

    _cache_set(cache_key, result)
    return result
