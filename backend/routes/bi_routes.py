"""
BI Routes Blueprint — /api/bi/* endpoints
Registered in app.py with a single register_blueprint() call.
ZERO changes to existing endpoints.
"""

from flask import Blueprint, request, jsonify
from services.bi_service import (
    research_product_intelligence,
    get_enriched_suppliers,
    get_product_materials,
    get_recipe_breakdown,
    get_business_products,
)
from services.plan_service import generate_business_plan
from services.companylens_service import (
    search_companies,
    get_exporters_for_product,
    format_for_supplier_prompt,
    _parse_city_from_address,
)
import logging

logger = logging.getLogger(__name__)

bi_bp = Blueprint("bi", __name__, url_prefix="/api/bi")


# ─── CORS preflight ───────────────────────────────────────────────────────────
@bi_bp.after_request
def add_cors(response):
    response.headers["Access-Control-Allow-Origin"] = "*"
    response.headers["Access-Control-Allow-Headers"] = "Content-Type, Authorization"
    response.headers["Access-Control-Allow-Methods"] = "GET, POST, OPTIONS"
    return response


@bi_bp.route("/research-product", methods=["POST", "OPTIONS"])
def research_product():
    if request.method == "OPTIONS":
        return jsonify({}), 200
    try:
        data = request.get_json() or {}
        business_type = data.get("business_type", "")
        product_name = data.get("product_name", "")

        if not business_type:
            return jsonify({"success": False, "error": "business_type is required"}), 400

        result = research_product_intelligence(business_type, product_name)
        return jsonify({"success": True, "data": result})

    except Exception as e:
        logger.error(f"research-product error: {e}")
        return jsonify({"success": False, "error": str(e), "fallback": True}), 500


@bi_bp.route("/enriched-suppliers", methods=["POST", "OPTIONS"])
def enriched_suppliers():
    if request.method == "OPTIONS":
        return jsonify({}), 200
    try:
        data = request.get_json() or {}
        business_type = data.get("business_type", "")
        product_name = data.get("product_name", "")
        city = data.get("city", "Winnipeg, Manitoba")

        if not business_type or not product_name:
            return jsonify({"success": False, "error": "business_type and product_name required"}), 400

        result = get_enriched_suppliers(business_type, product_name, city)
        return jsonify({"success": True, "data": result})

    except Exception as e:
        logger.error(f"enriched-suppliers error: {e}")
        return jsonify({"success": False, "error": str(e), "fallback": True}), 500


@bi_bp.route("/product-materials", methods=["POST", "OPTIONS"])
def product_materials():
    if request.method == "OPTIONS":
        return jsonify({}), 200
    try:
        data = request.get_json() or {}
        business_type = data.get("business_type", "")
        product_name = data.get("product_name", "")

        if not business_type or not product_name:
            return jsonify({"success": False, "error": "business_type and product_name required"}), 400

        result = get_product_materials(business_type, product_name)
        return jsonify({"success": True, "data": result})

    except Exception as e:
        logger.error(f"product-materials error: {e}")
        return jsonify({"success": False, "error": str(e), "fallback": True}), 500


@bi_bp.route("/recipe-breakdown", methods=["POST", "OPTIONS"])
def recipe_breakdown():
    if request.method == "OPTIONS":
        return jsonify({}), 200
    try:
        data = request.get_json() or {}
        business_type = data.get("business_type", "")
        product_name = data.get("product_name", "")

        if not business_type or not product_name:
            return jsonify({"success": False, "error": "business_type and product_name required"}), 400

        result = get_recipe_breakdown(business_type, product_name)
        return jsonify({"success": True, "data": result})

    except Exception as e:
        logger.error(f"recipe-breakdown error: {e}")
        return jsonify({"success": False, "error": str(e), "fallback": True}), 500


@bi_bp.route("/product-list", methods=["POST", "OPTIONS"])
def product_list():
    """Return business-specific products — replaces broken Supabase edge function."""
    if request.method == "OPTIONS":
        return jsonify({}), 200
    try:
        data = request.get_json() or {}
        business_name = data.get("businessName", "") or data.get("business_name", "")

        if not business_name:
            return jsonify({"success": False, "error": "businessName is required"}), 400

        result = get_business_products(business_name)
        # Return in the same format the frontend expects from the old edge function
        return jsonify({"success": True, "products": result.get("products", []), "data": result})

    except Exception as e:
        logger.error(f"product-list error: {e}")
        return jsonify({"success": False, "error": str(e), "products": []}), 500


@bi_bp.route("/generate-business-plan", methods=["POST", "OPTIONS"])
def complete_business_plan():
    """Generate a full business plan using the local backend to bypass Edge Function API Key issues."""
    if request.method == "OPTIONS":
        return jsonify({}), 200
        
    try:
        data = request.get_json() or {}
        user_profile = data.get("userProfile", {})
        selected_business = data.get("selectedBusiness", {})
        selected_product = data.get("selectedProduct", {})

        if not user_profile or not selected_business:
            return jsonify({"error": "userProfile and selectedBusiness are required"}), 400

        result = generate_business_plan(user_profile, selected_business, selected_product)
        
        if "error" in result:
             return jsonify(result), 500
             
        # The frontend expects the JSON to be at the root of the response
        return jsonify(result), 200

    except Exception as e:
        logger.error(f"Generate Business Plan error: {e}")
        return jsonify({"error": str(e)}), 500


# ─── CompanyLens — Real Canadian Company Search ───────────────────────────────

@bi_bp.route("/company-search", methods=["POST", "OPTIONS"])
def company_search():
    """Search real verified Canadian companies via CompanyLens API."""
    if request.method == "OPTIONS":
        return jsonify({}), 200
    try:
        data = request.get_json() or {}
        query = data.get("query", "")
        jurisdiction = data.get("jurisdiction", "canada")
        limit = min(int(data.get("limit", 10)), 20)

        if not query:
            return jsonify({"success": False, "error": "query is required"}), 400

        companies = search_companies(query, jurisdiction=jurisdiction, limit=limit)

        formatted = []
        for c in companies:
            formatted.append({
                "name": c.get("name", ""),
                "registration_number": c.get("number", ""),
                "status": c.get("status", ""),
                "type": c.get("typeNormalised", c.get("type", "")),
                "jurisdiction": c.get("jurisdictionName", "Canada"),
                "address": c.get("address", ""),
                "city": _parse_city_from_address(c.get("address", "")),
                "incorporated_date": c.get("incorporatedDate", ""),
                "industry_codes": c.get("industryCodes", []),
                "verified": True,
                "source": "Corporations Canada (CompanyLens)",
                "_links": c.get("_links", {}),
            })

        return jsonify({"success": True, "companies": formatted, "total": len(formatted)})

    except Exception as e:
        logger.error(f"company-search error: {e}")
        return jsonify({"success": False, "error": str(e)}), 500


@bi_bp.route("/exporters", methods=["POST", "OPTIONS"])
def get_exporters():
    """
    Get real verified Canadian exporter companies for a product,
    sourced from CompanyLens (Corporations Canada registry),
    enriched with AI-estimated export details.
    """
    if request.method == "OPTIONS":
        return jsonify({}), 200
    try:
        from services.bi_service import _call_ai
        data = request.get_json() or {}
        product_name = data.get("product_name", "")
        business_type = data.get("business_type", "")

        if not product_name:
            return jsonify({"success": False, "error": "product_name is required"}), 400

        # Fetch real Canadian exporter companies from CompanyLens
        cl_companies = get_exporters_for_product(product_name)
        logger.info(f"[Exporters] CompanyLens returned {len(cl_companies)} companies for '{product_name}'")

        companylens_block = format_for_supplier_prompt(cl_companies) if cl_companies else ""

        prompt = f"""You are a Canadian export trade expert.

Generate a list of verified Canadian exporter companies for: {product_name}
Business type: {business_type or "General"}

Return ONLY valid JSON:
{{
  "exporters": [
    {{
      "name": "Company Name",
      "registration_number": "Corporations Canada # or null",
      "country": "Canada",
      "city": "City, Province",
      "phone": null,
      "email": null,
      "website": null,
      "product_specialization": "What they export",
      "export_markets": ["USA", "UK"],
      "annual_export_volume": "e.g. $500K - $2M CAD",
      "certifications": ["e.g. ISO 9001", "CFIA Approved"],
      "min_order": "e.g. $1,000 CAD",
      "lead_time": "e.g. 2-3 weeks",
      "payment_terms": "e.g. Letter of Credit / Net 30",
      "pros": ["Advantage 1"],
      "cons": ["Limitation 1"],
      "verified": true,
      "source": "Corporations Canada (CompanyLens)"
    }}
  ],
  "export_tips": "Key tips for sourcing {product_name} from Canadian exporters"
}}
{companylens_block}

Generate entries for all registry companies (verified=true). Total 4-6 exporters.
"""

        result = _call_ai(
            prompt,
            "You are a Canadian export trade intelligence system. Use only real Canadian companies from the registry block. Set phone/email/website to null unless certain."
        )

        if not result or "exporters" not in result:
            result = {
                "exporters": [
                    {
                        "name": "Export Development Canada (EDC)",
                        "country": "Canada",
                        "city": "Ottawa, ON",
                        "phone": None,
                        "email": None,
                        "website": "www.edc.ca",
                        "product_specialization": f"Export financing and insurance for Canadian {product_name} exporters",
                        "export_markets": ["USA", "Europe", "Asia"],
                        "annual_export_volume": "Varies",
                        "certifications": ["Government of Canada"],
                        "min_order": "N/A",
                        "lead_time": "Contact for details",
                        "payment_terms": "Export financing available",
                        "pros": ["Government-backed", "Reduces export risk"],
                        "cons": ["Financing partner only"],
                        "verified": True,
                        "source": "Government of Canada",
                    }
                ],
                "export_tips": f"Contact Export Development Canada (edc.ca) and the Manitoba Export Initiative for help finding verified Canadian {product_name} exporters.",
                "_fallback": True,
            }

        return jsonify({"success": True, "data": result})

    except Exception as e:
        logger.error(f"exporters error: {e}")
        return jsonify({"success": False, "error": str(e)}), 500
