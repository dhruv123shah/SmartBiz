"""
Supabase Database Helper for Backend
Fetches supplier data from Supabase database
"""

import logging
import os
from supabase import create_client, Client

logger = logging.getLogger("smartbiz.db")

# Initialize Supabase client
SUPABASE_URL = os.getenv("SUPABASE_URL", "")
SUPABASE_KEY = os.getenv("SUPABASE_SERVICE_KEY", "")  # Use service key for backend

supabase_client: Client = None

if SUPABASE_URL and SUPABASE_KEY:
    try:
        supabase_client = create_client(SUPABASE_URL, SUPABASE_KEY)
        logger.debug("Supabase client initialized successfully")
    except Exception as e:
        logger.error("Failed to initialize Supabase client: %s", e)


def fetch_suppliers_from_db():
    """
    Fetch all suppliers from Supabase database
    Returns data in format compatible with existing AI agent
    """
    if not supabase_client:
        logger.debug("Supabase client not available, using dummy data")
        return None
    
    try:
        response = supabase_client.table('suppliers').select('*').execute()
        
        if not response.data:
            return None
        
        # Transform database format to API format expected by AI
        records = []
        for supplier in response.data:
            records.append({
                "EnterpriseName": supplier.get('enterprise_name'),
                "District": supplier.get('district'),
                "State": supplier.get('state'),
                "EnterpriseType": supplier.get('enterprise_type'),
                "MajorActivity": supplier.get('major_activity'),
                "IndustryCode": supplier.get('nic_code'),  # column holds a NAICS code
                "WhetherProdCommenced": "YES" if supplier.get('production_commenced') else "NO",
                "RegistrationDate": str(supplier.get('registration_date', '')),
                "contact_phone": supplier.get('contact_phone'),
                "contact_email": supplier.get('contact_email')
            })
        
        logger.debug(f"Fetched {len(records)} suppliers from database")
        return {"records": records}
        
    except Exception as e:
        logger.error("Failed to fetch suppliers from database: %s", e)
        return None
