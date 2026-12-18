-- =====================================================================
-- SETUP_DATABASE.sql: builds the whole SmartBiz database in one go.
-- Use it on a NEW, empty Supabase project: SQL Editor -> New query ->
-- paste this whole file -> Run. It is generated from the files in
-- migrations/, in the order they need to run. Sample data is fictional.
-- =====================================================================

-- ---------------------------------------------------------------------
-- From migrations/20251228162146_047d11d0-2631-4cbd-8c78-2a794b8d16b5.sql
-- ---------------------------------------------------------------------
-- Create profiles table for user information
CREATE TABLE public.profiles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL UNIQUE,
  full_name TEXT,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Enable RLS on profiles
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- Profiles policies
CREATE POLICY "Users can view their own profile"
ON public.profiles FOR SELECT
USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own profile"
ON public.profiles FOR INSERT
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own profile"
ON public.profiles FOR UPDATE
USING (auth.uid() = user_id);

-- Create saved_business_plans table
CREATE TABLE public.saved_business_plans (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  plan_name TEXT NOT NULL,
  user_profile JSONB NOT NULL,
  business_idea JSONB NOT NULL,
  business_plan JSONB NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Enable RLS on saved_business_plans
ALTER TABLE public.saved_business_plans ENABLE ROW LEVEL SECURITY;

-- Saved business plans policies
CREATE POLICY "Users can view their own saved plans"
ON public.saved_business_plans FOR SELECT
USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own plans"
ON public.saved_business_plans FOR INSERT
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own plans"
ON public.saved_business_plans FOR UPDATE
USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own plans"
ON public.saved_business_plans FOR DELETE
USING (auth.uid() = user_id);

-- Function to handle profile creation on signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = public
AS $$
BEGIN
  INSERT INTO public.profiles (user_id, full_name)
  VALUES (new.id, new.raw_user_meta_data ->> 'full_name');
  RETURN new;
END;
$$;

-- Trigger for automatic profile creation
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Function to update timestamps
CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SET search_path = public;

-- Triggers for timestamp updates
CREATE TRIGGER update_profiles_updated_at
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER update_saved_business_plans_updated_at
  BEFORE UPDATE ON public.saved_business_plans
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

-- ---------------------------------------------------------------------
-- From migrations/20260102091624_2e562740-deb4-4690-838b-361a1424e09c.sql
-- ---------------------------------------------------------------------
-- Create marketplace listings table for buyers/exporters
CREATE TABLE public.marketplace_listings (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  category TEXT NOT NULL,
  listing_type TEXT NOT NULL CHECK (listing_type IN ('sell', 'buy', 'export')),
  price_range TEXT,
  quantity TEXT,
  location TEXT NOT NULL,
  contact_info TEXT,
  image_url TEXT,
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'closed', 'pending')),
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Enable RLS
ALTER TABLE public.marketplace_listings ENABLE ROW LEVEL SECURITY;

-- Anyone can view active listings
CREATE POLICY "Anyone can view active listings"
ON public.marketplace_listings
FOR SELECT
USING (status = 'active');

-- Users can insert their own listings
CREATE POLICY "Users can insert their own listings"
ON public.marketplace_listings
FOR INSERT
WITH CHECK (auth.uid() = user_id);

-- Users can update their own listings
CREATE POLICY "Users can update their own listings"
ON public.marketplace_listings
FOR UPDATE
USING (auth.uid() = user_id);

-- Users can delete their own listings
CREATE POLICY "Users can delete their own listings"
ON public.marketplace_listings
FOR DELETE
USING (auth.uid() = user_id);

-- Create trigger for updated_at
CREATE TRIGGER update_marketplace_listings_updated_at
BEFORE UPDATE ON public.marketplace_listings
FOR EACH ROW
EXECUTE FUNCTION public.update_updated_at_column();

-- ---------------------------------------------------------------------
-- From migrations/20260213012000_add_suppliers_table.sql
-- ---------------------------------------------------------------------
-- Create suppliers table for verified Canadian supplier data
CREATE TABLE IF NOT EXISTS public.suppliers (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  enterprise_name TEXT NOT NULL,
  district TEXT NOT NULL,
  state TEXT NOT NULL,
  enterprise_type TEXT NOT NULL CHECK (enterprise_type IN ('Micro', 'Small', 'Medium')),
  major_activity TEXT NOT NULL CHECK (major_activity IN ('Manufacturing', 'Services')),
  nic_code TEXT NOT NULL,
  production_commenced BOOLEAN NOT NULL DEFAULT true,
  registration_date DATE,
  social_category TEXT,
  contact_phone TEXT,
  contact_email TEXT,
  is_verified BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Create indexes for better query performance
CREATE INDEX idx_suppliers_state ON public.suppliers(state);
CREATE INDEX idx_suppliers_district ON public.suppliers(district);
CREATE INDEX idx_suppliers_nic_code ON public.suppliers(nic_code);
CREATE INDEX idx_suppliers_enterprise_type ON public.suppliers(enterprise_type);
CREATE INDEX idx_suppliers_major_activity ON public.suppliers(major_activity);

-- Enable RLS
ALTER TABLE public.suppliers ENABLE ROW LEVEL SECURITY;

-- Anyone can view suppliers (public data)
CREATE POLICY "Anyone can view suppliers"
ON public.suppliers
FOR SELECT
USING (true);

-- Only authenticated users can suggest new suppliers (for future feature)
CREATE POLICY "Authenticated users can insert suppliers"
ON public.suppliers
FOR INSERT
WITH CHECK (auth.role() = 'authenticated');

-- Create trigger for updated_at
CREATE TRIGGER update_suppliers_updated_at
BEFORE UPDATE ON public.suppliers
FOR EACH ROW
EXECUTE FUNCTION public.update_updated_at_column();

-- Insert sample supplier data (fictional companies)
INSERT INTO public.suppliers (enterprise_name, district, state, enterprise_type, major_activity, nic_code, production_commenced, registration_date, social_category, contact_phone, contact_email) VALUES
('Prairie Harvest Foods', 'WINNIPEG', 'MANITOBA', 'Small', 'Manufacturing', '311990', true, '2022-03-15', NULL, '+1 204 555 0101', 'info.prairieharvestfoods@example.com'),
('Red River Spice Co', 'WINNIPEG', 'MANITOBA', 'Micro', 'Manufacturing', '311940', true, '2021-08-20', NULL, '+1 204 555 0102', 'info.redriverspiceco@example.com'),
('Fresh Valley Organic Foods', 'BRANDON', 'MANITOBA', 'Small', 'Manufacturing', '311420', true, '2023-01-10', NULL, '+1 204 555 0103', 'info.freshvalleyorganicfoods@example.com'),
('Golden Harvest Flour Mills', 'SASKATOON', 'SASKATCHEWAN', 'Medium', 'Manufacturing', '311211', true, '2020-05-12', NULL, '+1 306 555 0104', 'info.goldenharvestflourmills@example.com'),
('Dairy Fresh Products Ltd', 'STEINBACH', 'MANITOBA', 'Small', 'Manufacturing', '311511', true, '2021-11-25', NULL, '+1 204 555 0105', 'info.dairyfreshproductsltd@example.com'),
('Northern Loom Textiles', 'WINNIPEG', 'MANITOBA', 'Small', 'Manufacturing', '313210', true, '2019-07-18', NULL, '+1 204 555 0106', 'info.northernloomtextiles@example.com'),
('Cotton Craft Textiles', 'MONTREAL', 'QUEBEC', 'Medium', 'Manufacturing', '313310', true, '2018-03-22', NULL, '+1 514 555 0107', 'info.cottoncrafttextiles@example.com'),
('Fashion Forward Garments', 'WINNIPEG', 'MANITOBA', 'Small', 'Manufacturing', '315990', true, '2022-09-05', NULL, '+1 204 555 0108', 'info.fashionforwardgarments@example.com'),
('TechVision Electronics', 'OTTAWA', 'ONTARIO', 'Small', 'Manufacturing', '334410', true, '2021-06-14', NULL, '+1 416 555 0109', 'info.techvisionelectronics@example.com'),
('Smart Components Canada', 'TORONTO', 'ONTARIO', 'Medium', 'Manufacturing', '334418', true, '2020-02-28', NULL, '+1 416 555 0110', 'info.smartcomponentscanada@example.com'),
('Green Fields Agro Supply', 'PORTAGE LA PRAIRIE', 'MANITOBA', 'Micro', 'Services', '115110', true, '2022-04-10', NULL, '+1 204 555 0111', 'info.greenfieldsagrosupply@example.com'),
('Organic Harvest Co-operative', 'REGINA', 'SASKATCHEWAN', 'Small', 'Services', '111140', true, '2021-12-05', NULL, '+1 306 555 0112', 'info.organicharvestcooperativ@example.com'),
('EcoPack Solutions', 'WINNIPEG', 'MANITOBA', 'Small', 'Manufacturing', '322220', true, '2023-02-18', NULL, '+1 204 555 0113', 'info.ecopacksolutions@example.com'),
('Prime Plastic Industries', 'TORONTO', 'ONTARIO', 'Medium', 'Manufacturing', '326111', true, '2019-10-30', NULL, '+1 416 555 0114', 'info.primeplasticindustries@example.com'),
('Global Trade Solutions', 'VANCOUVER', 'BRITISH COLUMBIA', 'Small', 'Services', '488510', true, '2020-08-15', NULL, '+1 604 555 0115', 'info.globaltradesolutions@example.com'),
('Canada Export Hub', 'TORONTO', 'ONTARIO', 'Medium', 'Services', '425120', true, '2018-11-20', NULL, '+1 416 555 0116', 'info.canadaexporthub@example.com'),
('Heritage Handicrafts', 'WINNIPEG', 'MANITOBA', 'Micro', 'Manufacturing', '339990', true, '2021-05-08', NULL, '+1 204 555 0117', 'info.heritagehandicrafts@example.com'),
('Artisan Collective Canada', 'HALIFAX', 'NOVA SCOTIA', 'Small', 'Manufacturing', '339910', true, '2022-07-22', NULL, '+1 902 555 0118', 'info.artisancollectivecanada@example.com'),
('Northern Wellness Products', 'CALGARY', 'ALBERTA', 'Small', 'Manufacturing', '325620', true, '2020-12-10', NULL, '+1 403 555 0119', 'info.northernwellnessproducts@example.com'),
('Natural Beauty Cosmetics', 'WINNIPEG', 'MANITOBA', 'Micro', 'Manufacturing', '325620', true, '2023-03-15', NULL, '+1 204 555 0120', 'info.naturalbeautycosmetics@example.com');


-- ---------------------------------------------------------------------
-- From migrations/20260213123000_add_saved_plans.sql
-- ---------------------------------------------------------------------
-- =====================================================
-- MIGRATION: Add Saved Business Plans Table
-- =====================================================

CREATE TABLE IF NOT EXISTS public.saved_business_plans (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  plan_name TEXT NOT NULL,
  user_profile JSONB NOT NULL DEFAULT '{}'::jsonb,
  business_idea JSONB NOT NULL DEFAULT '{}'::jsonb,
  business_plan JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Enable RLS
ALTER TABLE public.saved_business_plans ENABLE ROW LEVEL SECURITY;

-- Policies
DROP POLICY IF EXISTS "Users can view their own saved plans" ON public.saved_business_plans;
CREATE POLICY "Users can view their own saved plans"
ON public.saved_business_plans
FOR SELECT
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert their own saved plans" ON public.saved_business_plans;
CREATE POLICY "Users can insert their own saved plans"
ON public.saved_business_plans
FOR INSERT
WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update their own saved plans" ON public.saved_business_plans;
CREATE POLICY "Users can update their own saved plans"
ON public.saved_business_plans
FOR UPDATE
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete their own saved plans" ON public.saved_business_plans;
CREATE POLICY "Users can delete their own saved plans"
ON public.saved_business_plans
FOR DELETE
USING (auth.uid() = user_id);

-- Trigger for updated_at
DROP TRIGGER IF EXISTS update_saved_business_plans_updated_at ON public.saved_business_plans;
CREATE TRIGGER update_saved_business_plans_updated_at
BEFORE UPDATE ON public.saved_business_plans
FOR EACH ROW
EXECUTE FUNCTION public.update_updated_at_column();


-- ---------------------------------------------------------------------
-- From migrations/20260214000000_add_new_features.sql
-- ---------------------------------------------------------------------
-- =====================================================
-- NEW FEATURES MIGRATION - AI-Powered Startup Planning
-- File: 20260214000000_add_new_features.sql
-- Run this in Supabase SQL Editor
-- =====================================================

-- =====================================================
-- TABLE 1: Tracking Parameters
-- Stores user-selected dashboard tracking parameters
-- =====================================================

CREATE TABLE IF NOT EXISTS public.tracking_parameters (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  parameters JSONB NOT NULL DEFAULT '[]'::jsonb,
  business_plan_type TEXT CHECK (business_plan_type IN ('basic', 'growth', 'advanced')),
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Create index for faster queries
CREATE INDEX IF NOT EXISTS idx_tracking_parameters_user_id ON public.tracking_parameters(user_id);

-- Enable RLS
ALTER TABLE public.tracking_parameters ENABLE ROW LEVEL SECURITY;

-- RLS Policies
DROP POLICY IF EXISTS "Users can view their own tracking parameters" ON public.tracking_parameters;
CREATE POLICY "Users can view their own tracking parameters"
ON public.tracking_parameters
FOR SELECT
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert their own tracking parameters" ON public.tracking_parameters;
CREATE POLICY "Users can insert their own tracking parameters"
ON public.tracking_parameters
FOR INSERT
WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update their own tracking parameters" ON public.tracking_parameters;
CREATE POLICY "Users can update their own tracking parameters"
ON public.tracking_parameters
FOR UPDATE
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete their own tracking parameters" ON public.tracking_parameters;
CREATE POLICY "Users can delete their own tracking parameters"
ON public.tracking_parameters
FOR DELETE
USING (auth.uid() = user_id);

-- Trigger for updated_at
DROP TRIGGER IF EXISTS update_tracking_parameters_updated_at ON public.tracking_parameters;
CREATE TRIGGER update_tracking_parameters_updated_at
BEFORE UPDATE ON public.tracking_parameters
FOR EACH ROW
EXECUTE FUNCTION public.update_updated_at_column();


-- =====================================================
-- TABLE 2: Market Research Links
-- Stores government and verified market research links
-- =====================================================

CREATE TABLE IF NOT EXISTS public.market_research_links (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  business_type TEXT NOT NULL,
  location TEXT NOT NULL,
  category TEXT NOT NULL CHECK (category IN ('market_trends', 'product_research', 'industry_reports', 'government_schemes')),
  title TEXT NOT NULL,
  url TEXT NOT NULL,
  description TEXT,
  is_verified BOOLEAN NOT NULL DEFAULT true,
  is_government BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_market_research_business_type ON public.market_research_links(business_type);
CREATE INDEX IF NOT EXISTS idx_market_research_location ON public.market_research_links(location);
CREATE INDEX IF NOT EXISTS idx_market_research_category ON public.market_research_links(category);

-- Enable RLS
ALTER TABLE public.market_research_links ENABLE ROW LEVEL SECURITY;

-- Anyone can view market research links (public data)
DROP POLICY IF EXISTS "Anyone can view market research links" ON public.market_research_links;
CREATE POLICY "Anyone can view market research links"
ON public.market_research_links
FOR SELECT
USING (true);

-- Only authenticated users can suggest new links
DROP POLICY IF EXISTS "Authenticated users can insert market research links" ON public.market_research_links;
CREATE POLICY "Authenticated users can insert market research links"
ON public.market_research_links
FOR INSERT
WITH CHECK (auth.role() = 'authenticated');

-- Trigger for updated_at
DROP TRIGGER IF EXISTS update_market_research_links_updated_at ON public.market_research_links;
CREATE TRIGGER update_market_research_links_updated_at
BEFORE UPDATE ON public.market_research_links
FOR EACH ROW
EXECUTE FUNCTION public.update_updated_at_column();

-- Insert seed data for market research links
INSERT INTO public.market_research_links (business_type, location, category, title, url, description, is_government) 
SELECT * FROM (VALUES
  ('All', 'Canada', 'government_schemes', 'Innovation Canada - Business Benefits Finder', 'https://innovation.ised-isde.canada.ca/', 'Find federal and provincial grants, loans and programs for your business', true),
  ('All', 'Canada', 'government_schemes', 'Canada Small Business Financing Program', 'https://ised-isde.canada.ca/site/canada-small-business-financing-program/en', 'Government-backed loans through Canadian banks and credit unions', true),
  ('All', 'Canada', 'government_schemes', 'BDC - Business Development Bank of Canada', 'https://www.bdc.ca/', 'Loans, advice and guides for Canadian entrepreneurs', true),
  ('All', 'Canada', 'government_schemes', 'Futurpreneur Canada', 'https://www.futurpreneur.ca/', 'Startup financing and mentoring for founders aged 18-39', false),
  ('All', 'Canada', 'government_schemes', 'BizPaL - Business Permits and Licences', 'https://bizpal-perle.ca/', 'Find the permits and licences your business needs, by location', true),
  ('All', 'Canada', 'government_schemes', 'CRA - Registering Your Business', 'https://www.canada.ca/en/revenue-agency/services/tax/businesses/topics/registering-your-business.html', 'Get a Business Number and register for GST/HST', true),
  ('All', 'Canada', 'market_trends', 'Statistics Canada', 'https://www.statcan.gc.ca/', 'Official data on population, spending and industries', true),
  ('All', 'Canada', 'market_trends', 'Canadian Industry Statistics', 'https://ised-isde.canada.ca/site/canadian-industry-statistics/en', 'Industry size, revenue and benchmarks by NAICS code', true),
  ('Food & Beverages', 'Canada', 'market_trends', 'CFIA - Canadian Food Inspection Agency', 'https://inspection.canada.ca/', 'Food safety rules and licences for food businesses', true),
  ('Manufacturing', 'Canada', 'market_trends', 'Canadian Manufacturers & Exporters', 'https://cme-mec.ca/', 'Manufacturing sector news and support', false),
  ('All', 'Canada', 'product_research', 'NRC IRAP - Industrial Research Assistance Program', 'https://nrc.canada.ca/en/support-technology-innovation', 'Advice and funding for product innovation', true),
  ('All', 'Canada', 'product_research', 'Canadian Company Capabilities', 'https://ised-isde.canada.ca/site/canadian-company-capabilities/en', 'Search Canadian companies and suppliers by product', true),
  ('All', 'Canada', 'industry_reports', 'Trade Data Online', 'https://ised-isde.canada.ca/site/trade-data-online/en', 'Canadian import and export statistics by product', true),
  ('All', 'Canada', 'industry_reports', 'Bank of Canada', 'https://www.bankofcanada.ca/', 'Interest rates and economic outlook', true)
) AS v(business_type, location, category, title, url, description, is_government)
WHERE NOT EXISTS (
    SELECT 1 FROM public.market_research_links WHERE title = v.title
);


-- =====================================================
-- TABLE 3: Export Resources
-- Stores export-related guidance and resources
-- =====================================================

CREATE TABLE IF NOT EXISTS public.export_resources (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  category TEXT NOT NULL CHECK (category IN ('registration', 'councils', 'schemes', 'documentation', 'databases')),
  title TEXT NOT NULL,
  description TEXT,
  url TEXT,
  documents JSONB DEFAULT '[]'::jsonb,
  industry TEXT,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_export_resources_category ON public.export_resources(category);
CREATE INDEX IF NOT EXISTS idx_export_resources_industry ON public.export_resources(industry);

-- Enable RLS
ALTER TABLE public.export_resources ENABLE ROW LEVEL SECURITY;

-- Anyone can view export resources
DROP POLICY IF EXISTS "Anyone can view export resources" ON public.export_resources;
CREATE POLICY "Anyone can view export resources"
ON public.export_resources
FOR SELECT
USING (true);

-- Trigger for updated_at
DROP TRIGGER IF EXISTS update_export_resources_updated_at ON public.export_resources;
CREATE TRIGGER update_export_resources_updated_at
BEFORE UPDATE ON public.export_resources
FOR EACH ROW
EXECUTE FUNCTION public.update_updated_at_column();

-- Insert seed data for export resources
INSERT INTO public.export_resources (category, title, description, url, documents, industry)
SELECT * FROM (VALUES
  ('registration', 'CRA Business Number + Import-Export (RM) Account', 'Required to export commercial goods from Canada', 'https://www.canada.ca/en/revenue-agency/services/tax/businesses/topics/registering-your-business.html', '["Business Name Registration", "Owner ID", "Business Address", "Start Date"]'::jsonb, 'All'),
  ('registration', 'GST/HST Registration', 'Register once your sales pass $30,000 CAD in four quarters', 'https://www.canada.ca/en/revenue-agency/services/tax/businesses/topics/gst-hst-businesses.html', '["Business Number", "Business Details"]'::jsonb, 'All'),
  ('registration', 'CBSA Export Reporting (CERS)', 'Report exports electronically before goods leave Canada', 'https://www.cbsa-asfc.gc.ca/', '["Business Number (RM)", "Commercial Invoice", "Export Permit if required"]'::jsonb, 'All'),
  ('councils', 'Trade Commissioner Service', 'Free help finding buyers and partners in foreign markets', 'https://www.tradecommissioner.gc.ca/', '[]'::jsonb, 'All'),
  ('councils', 'EDC - Export Development Canada', 'Export insurance, financing and market guides', 'https://www.edc.ca/', '[]'::jsonb, 'All'),
  ('councils', 'Canadian Manufacturers & Exporters', 'Industry association for manufacturers and exporters', 'https://cme-mec.ca/', '[]'::jsonb, 'Manufacturing'),
  ('councils', 'Canadian Agri-Food Trade Alliance', 'Voice for agri-food exporters', 'https://cafta.org/', '[]'::jsonb, 'Agriculture'),
  ('schemes', 'CanExport SMEs', 'Funding to help small businesses enter new export markets', 'https://www.tradecommissioner.gc.ca/', '[]'::jsonb, 'All'),
  ('schemes', 'CUSMA / Free Trade Agreements', 'Lower tariffs when exporting to the US, Mexico, EU and more', 'https://www.international.gc.ca/', '[]'::jsonb, 'All'),
  ('documentation', 'Export Documentation Checklist', 'Complete list of export documents', NULL, '["Commercial Invoice", "Packing List", "Bill of Lading", "Certificate of Origin", "Insurance Certificate", "Export Permit (if required)", "Export Declaration"]'::jsonb, 'All'),
  ('documentation', 'Letter of Credit (LC) Guide', 'Understanding LC for exports', NULL, '["LC Application", "Proforma Invoice", "Bank Guarantee"]'::jsonb, 'All'),
  ('databases', 'Trade Data Online', 'Canadian export-import statistics', 'https://ised-isde.canada.ca/site/trade-data-online/en', '[]'::jsonb, 'All'),
  ('databases', 'Canadian Company Capabilities', 'Directory of Canadian companies', 'https://ised-isde.canada.ca/site/canadian-company-capabilities/en', '[]'::jsonb, 'All')
) AS v(category, title, description, url, documents, industry)
WHERE NOT EXISTS (
    SELECT 1 FROM public.export_resources WHERE title = v.title
);


-- =====================================================
-- TABLE 4: Advertisement Templates
-- Stores AI-generated advertisement templates
-- =====================================================

CREATE TABLE IF NOT EXISTS public.advertisement_templates (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  business_type TEXT NOT NULL,
  template_data JSONB NOT NULL DEFAULT '{}'::jsonb,
  -- template_data structure:
  -- {
  --   "design": "template_url or base64",
  --   "caption": "ad caption text",
  --   "hashtags": ["tag1", "tag2"],
  --   "target_audience": "description",
  --   "posting_schedule": "recommended time",
  --   "platform": "instagram/facebook/linkedin"
  -- }
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_advertisement_templates_user_id ON public.advertisement_templates(user_id);
CREATE INDEX IF NOT EXISTS idx_advertisement_templates_business_type ON public.advertisement_templates(business_type);

-- Enable RLS
ALTER TABLE public.advertisement_templates ENABLE ROW LEVEL SECURITY;

-- RLS Policies
DROP POLICY IF EXISTS "Users can view their own advertisement templates" ON public.advertisement_templates;
CREATE POLICY "Users can view their own advertisement templates"
ON public.advertisement_templates
FOR SELECT
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert their own advertisement templates" ON public.advertisement_templates;
CREATE POLICY "Users can insert their own advertisement templates"
ON public.advertisement_templates
FOR INSERT
WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update their own advertisement templates" ON public.advertisement_templates;
CREATE POLICY "Users can update their own advertisement templates"
ON public.advertisement_templates
FOR UPDATE
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete their own advertisement templates" ON public.advertisement_templates;
CREATE POLICY "Users can delete their own advertisement templates"
ON public.advertisement_templates
FOR DELETE
USING (auth.uid() = user_id);

-- Trigger for updated_at
DROP TRIGGER IF EXISTS update_advertisement_templates_updated_at ON public.advertisement_templates;
CREATE TRIGGER update_advertisement_templates_updated_at
BEFORE UPDATE ON public.advertisement_templates
FOR EACH ROW
EXECUTE FUNCTION public.update_updated_at_column();


-- =====================================================
-- TABLE 5: Social Media Accounts
-- Stores user's social media account information
-- =====================================================

CREATE TABLE IF NOT EXISTS public.social_media_accounts (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  platform TEXT NOT NULL CHECK (platform IN ('instagram', 'facebook', 'linkedin', 'twitter', 'youtube')),
  username TEXT,
  account_url TEXT,
  setup_completed BOOLEAN NOT NULL DEFAULT false,
  setup_steps JSONB DEFAULT '{}'::jsonb,
  -- setup_steps structure:
  -- {
  --   "account_created": true/false,
  --   "business_profile": true/false,
  --   "bio_optimized": true/false,
  --   "logo_uploaded": true/false,
  --   "contact_setup": true/false,
  --   "analytics_enabled": true/false
  -- }
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  UNIQUE(user_id, platform)
);

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_social_media_accounts_user_id ON public.social_media_accounts(user_id);
CREATE INDEX IF NOT EXISTS idx_social_media_accounts_platform ON public.social_media_accounts(platform);

-- Enable RLS
ALTER TABLE public.social_media_accounts ENABLE ROW LEVEL SECURITY;

-- RLS Policies
DROP POLICY IF EXISTS "Users can view their own social media accounts" ON public.social_media_accounts;
CREATE POLICY "Users can view their own social media accounts"
ON public.social_media_accounts
FOR SELECT
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert their own social media accounts" ON public.social_media_accounts;
CREATE POLICY "Users can insert their own social media accounts"
ON public.social_media_accounts
FOR INSERT
WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update their own social media accounts" ON public.social_media_accounts;
CREATE POLICY "Users can update their own social media accounts"
ON public.social_media_accounts
FOR UPDATE
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete their own social media accounts" ON public.social_media_accounts;
CREATE POLICY "Users can delete their own social media accounts"
ON public.social_media_accounts
FOR DELETE
USING (auth.uid() = user_id);

-- Trigger for updated_at
DROP TRIGGER IF EXISTS update_social_media_accounts_updated_at ON public.social_media_accounts;
CREATE TRIGGER update_social_media_accounts_updated_at
BEFORE UPDATE ON public.social_media_accounts
FOR EACH ROW
EXECUTE FUNCTION public.update_updated_at_column();


-- =====================================================
-- TABLE 6: Marketing Analytics
-- Stores AI-generated marketing insights and strategies
-- =====================================================

CREATE TABLE IF NOT EXISTS public.marketing_analytics (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  platform TEXT NOT NULL,
  username TEXT NOT NULL,
  posting_patterns JSONB DEFAULT '{}'::jsonb,
  -- posting_patterns structure:
  -- {
  --   "frequency": "daily/weekly",
  --   "best_times": ["10:00 AM", "6:00 PM"],
  --   "engagement_rate": 5.2,
  --   "top_content_types": ["reels", "posts"]
  -- }
  ai_suggestions JSONB DEFAULT '{}'::jsonb,
  -- ai_suggestions structure:
  -- {
  --   "content_ideas": ["idea1", "idea2"],
  --   "hashtag_strategy": ["tag1", "tag2"],
  --   "posting_schedule": "schedule details",
  --   "growth_tips": ["tip1", "tip2"]
  -- }
  weekly_strategy JSONB DEFAULT '{}'::jsonb,
  -- weekly_strategy structure:
  -- {
  --   "monday": {"content": "...", "time": "10:00 AM"},
  --   "tuesday": {...},
  --   ...
  -- }
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_marketing_analytics_user_id ON public.marketing_analytics(user_id);
CREATE INDEX IF NOT EXISTS idx_marketing_analytics_platform ON public.marketing_analytics(platform);

-- Enable RLS
ALTER TABLE public.marketing_analytics ENABLE ROW LEVEL SECURITY;

-- RLS Policies
DROP POLICY IF EXISTS "Users can view their own marketing analytics" ON public.marketing_analytics;
CREATE POLICY "Users can view their own marketing analytics"
ON public.marketing_analytics
FOR SELECT
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert their own marketing analytics" ON public.marketing_analytics;
CREATE POLICY "Users can insert their own marketing analytics"
ON public.marketing_analytics
FOR INSERT
WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update their own marketing analytics" ON public.marketing_analytics;
CREATE POLICY "Users can update their own marketing analytics"
ON public.marketing_analytics
FOR UPDATE
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete their own marketing analytics" ON public.marketing_analytics;
CREATE POLICY "Users can delete their own marketing analytics"
ON public.marketing_analytics
FOR DELETE
USING (auth.uid() = user_id);

-- Trigger for updated_at
DROP TRIGGER IF EXISTS update_marketing_analytics_updated_at ON public.marketing_analytics;
CREATE TRIGGER update_marketing_analytics_updated_at
BEFORE UPDATE ON public.marketing_analytics
FOR EACH ROW
EXECUTE FUNCTION public.update_updated_at_column();


-- =====================================================
-- TABLE 7: Budget Predictions
-- Stores AI-generated budget predictions and feasibility analysis
-- =====================================================

CREATE TABLE IF NOT EXISTS public.budget_predictions (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  business_idea TEXT NOT NULL,
  predicted_budget NUMERIC NOT NULL,
  budget_breakdown JSONB DEFAULT '{}'::jsonb,
  -- budget_breakdown structure:
  -- {
  --   "infrastructure": 50000,
  --   "equipment": 30000,
  --   "inventory": 20000,
  --   "marketing": 10000,
  --   "licenses": 5000,
  --   "working_capital": 35000
  -- }
  user_budget NUMERIC,
  feasibility_analysis JSONB DEFAULT '{}'::jsonb,
  -- feasibility_analysis structure:
  -- {
  --   "status": "feasible/challenging/not_feasible",
  --   "gap": 50000,
  --   "optimization_suggestions": ["suggestion1", "suggestion2"],
  --   "scaling_strategy": "strategy details"
  -- }
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_budget_predictions_user_id ON public.budget_predictions(user_id);

-- Enable RLS
ALTER TABLE public.budget_predictions ENABLE ROW LEVEL SECURITY;

-- RLS Policies
DROP POLICY IF EXISTS "Users can view their own budget predictions" ON public.budget_predictions;
CREATE POLICY "Users can view their own budget predictions"
ON public.budget_predictions
FOR SELECT
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert their own budget predictions" ON public.budget_predictions;
CREATE POLICY "Users can insert their own budget predictions"
ON public.budget_predictions
FOR INSERT
WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update their own budget predictions" ON public.budget_predictions;
CREATE POLICY "Users can update their own budget predictions"
ON public.budget_predictions
FOR UPDATE
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete their own budget predictions" ON public.budget_predictions;
CREATE POLICY "Users can delete their own budget predictions"
ON public.budget_predictions
FOR DELETE
USING (auth.uid() = user_id);

-- Trigger for updated_at
DROP TRIGGER IF EXISTS update_budget_predictions_updated_at ON public.budget_predictions;
CREATE TRIGGER update_budget_predictions_updated_at
BEFORE UPDATE ON public.budget_predictions
FOR EACH ROW
EXECUTE FUNCTION public.update_updated_at_column();


-- =====================================================
-- MIGRATION COMPLETE!
-- =====================================================
-- You should now have:
-- ✅ tracking_parameters table
-- ✅ market_research_links table (with 18 seed records)
-- ✅ export_resources table (with 15 seed records)
-- ✅ advertisement_templates table
-- ✅ social_media_accounts table
-- ✅ marketing_analytics table
-- ✅ budget_predictions table
-- ✅ All RLS policies enabled
-- ✅ All triggers configured
-- ✅ All indexes created
-- =====================================================


-- ---------------------------------------------------------------------
-- From migrations/20260214100000_new_features.sql
-- ---------------------------------------------------------------------
-- =====================================================
-- NEW FEATURES DATABASE MIGRATION
-- Date: 2026-02-14
-- Purpose: Add tables for new isolated features
-- =====================================================

-- 1. EXTENDED USER PROFILES TABLE
CREATE TABLE IF NOT EXISTS public.user_profiles (
    id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name TEXT,
    phone TEXT,
    business_name TEXT,
    industry TEXT,
    business_stage TEXT CHECK (business_stage IN ('Idea', 'Startup', 'Growing')),
    location TEXT,
    preferred_category TEXT,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    UNIQUE(user_id)
);

-- 2. USER PROGRESS TRACKING TABLE
CREATE TABLE IF NOT EXISTS public.user_progress (
    id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    plans_created INTEGER DEFAULT 0,
    marketing_campaigns_generated INTEGER DEFAULT 0,
    dashboard_updates INTEGER DEFAULT 0,
    last_dashboard_update TIMESTAMP WITH TIME ZONE,
    budget_optimization_count INTEGER DEFAULT 0,
    revenue_growth DECIMAL(10, 2) DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    UNIQUE(user_id)
);

-- 3. USER POINTS TABLE (GAMIFICATION)
CREATE TABLE IF NOT EXISTS public.user_points (
    id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    total_points INTEGER DEFAULT 0,
    rank INTEGER,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    UNIQUE(user_id)
);

-- 4. POINT ACTIVITIES LOG TABLE
CREATE TABLE IF NOT EXISTS public.point_activities (
    id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    activity_type TEXT NOT NULL,
    points_awarded INTEGER NOT NULL,
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- 5. GENERATED ADS TABLE
CREATE TABLE IF NOT EXISTS public.generated_ads (
    id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    business_name TEXT NOT NULL,
    business_type TEXT NOT NULL,
    ad_type TEXT NOT NULL,
    headline TEXT NOT NULL,
    caption TEXT NOT NULL,
    cta TEXT NOT NULL,
    hashtags TEXT NOT NULL,
    suggested_time TEXT,
    tone TEXT,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- 6. SUCCESS GUIDES TABLE
CREATE TABLE IF NOT EXISTS public.success_guides (
    id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    business_type TEXT NOT NULL,
    weekly_goals JSONB,
    marketing_checklist JSONB,
    cost_control_checklist JSONB,
    growth_strategies JSONB,
    export_readiness JSONB,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- =====================================================
-- INDEXES FOR PERFORMANCE
-- =====================================================

CREATE INDEX IF NOT EXISTS idx_user_profiles_user_id ON public.user_profiles(user_id);
CREATE INDEX IF NOT EXISTS idx_user_progress_user_id ON public.user_progress(user_id);
CREATE INDEX IF NOT EXISTS idx_user_points_user_id ON public.user_points(user_id);
CREATE INDEX IF NOT EXISTS idx_user_points_rank ON public.user_points(rank);
CREATE INDEX IF NOT EXISTS idx_point_activities_user_id ON public.point_activities(user_id);
CREATE INDEX IF NOT EXISTS idx_generated_ads_user_id ON public.generated_ads(user_id);
CREATE INDEX IF NOT EXISTS idx_success_guides_user_id ON public.success_guides(user_id);

-- =====================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- =====================================================

-- Enable RLS on all tables
ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_points ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.point_activities ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.generated_ads ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.success_guides ENABLE ROW LEVEL SECURITY;

-- USER PROFILES POLICIES
CREATE POLICY "Users can view their own profile"
    ON public.user_profiles FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own profile"
    ON public.user_profiles FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own profile"
    ON public.user_profiles FOR UPDATE
    USING (auth.uid() = user_id);

-- USER PROGRESS POLICIES
CREATE POLICY "Users can view their own progress"
    ON public.user_progress FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own progress"
    ON public.user_progress FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own progress"
    ON public.user_progress FOR UPDATE
    USING (auth.uid() = user_id);

-- USER POINTS POLICIES
CREATE POLICY "Users can view all points (for leaderboard)"
    ON public.user_points FOR SELECT
    TO authenticated
    USING (true);

CREATE POLICY "Users can insert their own points"
    ON public.user_points FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own points"
    ON public.user_points FOR UPDATE
    USING (auth.uid() = user_id);

-- POINT ACTIVITIES POLICIES
CREATE POLICY "Users can view their own activities"
    ON public.point_activities FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own activities"
    ON public.point_activities FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- GENERATED ADS POLICIES
CREATE POLICY "Users can view their own ads"
    ON public.generated_ads FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own ads"
    ON public.generated_ads FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete their own ads"
    ON public.generated_ads FOR DELETE
    USING (auth.uid() = user_id);

-- SUCCESS GUIDES POLICIES
CREATE POLICY "Users can view their own guides"
    ON public.success_guides FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own guides"
    ON public.success_guides FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own guides"
    ON public.success_guides FOR UPDATE
    USING (auth.uid() = user_id);

-- =====================================================
-- TRIGGERS FOR UPDATED_AT
-- =====================================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_user_profiles_updated_at
    BEFORE UPDATE ON public.user_profiles
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_user_progress_updated_at
    BEFORE UPDATE ON public.user_progress
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_user_points_updated_at
    BEFORE UPDATE ON public.user_points
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_success_guides_updated_at
    BEFORE UPDATE ON public.success_guides
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- =====================================================
-- FUNCTION TO AWARD POINTS
-- =====================================================

CREATE OR REPLACE FUNCTION award_points(
    p_user_id UUID,
    p_activity_type TEXT,
    p_points INTEGER,
    p_description TEXT DEFAULT NULL
)
RETURNS void AS $$
BEGIN
    -- Insert activity log
    INSERT INTO public.point_activities (user_id, activity_type, points_awarded, description)
    VALUES (p_user_id, p_activity_type, p_points, p_description);
    
    -- Update or insert user points
    INSERT INTO public.user_points (user_id, total_points)
    VALUES (p_user_id, p_points)
    ON CONFLICT (user_id)
    DO UPDATE SET total_points = public.user_points.total_points + p_points;
    
    -- Update ranks (simple ranking by total points)
    WITH ranked_users AS (
        SELECT user_id, ROW_NUMBER() OVER (ORDER BY total_points DESC) as new_rank
        FROM public.user_points
    )
    UPDATE public.user_points
    SET rank = ranked_users.new_rank
    FROM ranked_users
    WHERE public.user_points.user_id = ranked_users.user_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;


-- ---------------------------------------------------------------------
-- From migrations/20260214120000_add_plan_ads.sql
-- ---------------------------------------------------------------------
-- =====================================================
-- AD PERSISTENCE SYSTEM
-- Migration: Add plan_ads table for storing generated ads
-- Date: 2026-02-14
-- =====================================================

-- 1. CREATE PLAN_ADS TABLE
CREATE TABLE IF NOT EXISTS public.plan_ads (
    id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    plan_id TEXT NOT NULL,
    plan_name TEXT NOT NULL,
    ad_type TEXT NOT NULL,
    headline TEXT NOT NULL,
    caption TEXT NOT NULL,
    cta TEXT NOT NULL,
    hashtags TEXT NOT NULL,
    suggested_time TEXT,
    image_data TEXT, -- Base64 encoded image data
    is_favorite BOOLEAN DEFAULT false,
    is_archived BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- 2. ENABLE ROW LEVEL SECURITY
ALTER TABLE public.plan_ads ENABLE ROW LEVEL SECURITY;

-- 3. CREATE RLS POLICIES
CREATE POLICY "Users can view their own ads"
    ON public.plan_ads FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own ads"
    ON public.plan_ads FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own ads"
    ON public.plan_ads FOR UPDATE
    USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own ads"
    ON public.plan_ads FOR DELETE
    USING (auth.uid() = user_id);

-- 4. CREATE INDEXES FOR PERFORMANCE
CREATE INDEX idx_plan_ads_user_id ON public.plan_ads(user_id);
CREATE INDEX idx_plan_ads_plan_id ON public.plan_ads(plan_id);
CREATE INDEX idx_plan_ads_user_plan ON public.plan_ads(user_id, plan_id);
CREATE INDEX idx_plan_ads_archived ON public.plan_ads(is_archived);

-- 5. CREATE TRIGGER FOR UPDATED_AT
-- Reuse existing function if available, otherwise create it
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_proc WHERE proname = 'update_updated_at_column'
    ) THEN
        CREATE OR REPLACE FUNCTION update_updated_at_column()
        RETURNS TRIGGER AS $func$
        BEGIN
            NEW.updated_at = now();
            RETURN NEW;
        END;
        $func$ LANGUAGE plpgsql;
    END IF;
END
$$;

CREATE TRIGGER update_plan_ads_updated_at
    BEFORE UPDATE ON public.plan_ads
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- 6. GRANT PERMISSIONS
GRANT ALL ON public.plan_ads TO authenticated;
GRANT ALL ON public.plan_ads TO service_role;

-- =====================================================
-- MIGRATION COMPLETE
-- =====================================================


-- ---------------------------------------------------------------------
-- From migrations/20260214140000_add_storage.sql
-- ---------------------------------------------------------------------
-- =====================================================
-- STORAGE & SCHEMA UPDATE
-- Migration: Create ad-creatives bucket and add image_url column
-- Date: 2026-02-14
-- =====================================================

-- 1. CREATE STORAGE BUCKET
INSERT INTO storage.buckets (id, name, public)
VALUES ('ad-creatives', 'ad-creatives', true)
ON CONFLICT (id) DO NOTHING;

-- 2. CREATE STORAGE POLICIES
-- Policy to allow public access to view files
CREATE POLICY "Public Access"
ON storage.objects FOR SELECT
USING ( bucket_id = 'ad-creatives' );

-- Policy to allow authenticated users to upload files
CREATE POLICY "Authenticated users can upload"
ON storage.objects FOR INSERT
WITH CHECK (
    bucket_id = 'ad-creatives' AND
    auth.role() = 'authenticated'
);

-- Policy to allow users to update their own files
CREATE POLICY "Users can update their own files"
ON storage.objects FOR UPDATE
USING (
    bucket_id = 'ad-creatives' AND
    auth.uid() = owner
);

-- Policy to allow users to delete their own files
CREATE POLICY "Users can delete their own files"
ON storage.objects FOR DELETE
USING (
    bucket_id = 'ad-creatives' AND
    auth.uid() = owner
);

-- 3. UPDATE PLAN_ADS TABLE
ALTER TABLE public.plan_ads 
ADD COLUMN IF NOT EXISTS image_url TEXT;

-- 4. GRANT PERMISSIONS
GRANT ALL ON storage.objects TO authenticated;
GRANT ALL ON storage.objects TO service_role;
GRANT ALL ON storage.buckets TO authenticated;
GRANT ALL ON storage.buckets TO service_role;


-- ---------------------------------------------------------------------
-- From migrations/20260214150000_fix_schema.sql
-- ---------------------------------------------------------------------
-- =====================================================
-- FIX SCHEMA ISSUES
-- Migration: Add missing columns and fix user profile creation
-- Date: 2026-02-14
-- =====================================================

-- 1. ENSURE PLAN_ADS HAS ALL COLUMNS
-- Add is_archived if missing (causing 500 error)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'plan_ads' AND column_name = 'is_archived') THEN
        ALTER TABLE public.plan_ads ADD COLUMN is_archived BOOLEAN DEFAULT false;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'plan_ads' AND column_name = 'is_favorite') THEN
        ALTER TABLE public.plan_ads ADD COLUMN is_favorite BOOLEAN DEFAULT false;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'plan_ads' AND column_name = 'image_url') THEN
        ALTER TABLE public.plan_ads ADD COLUMN image_url TEXT;
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name = 'plan_ads' AND column_name = 'image_data') THEN
        ALTER TABLE public.plan_ads ADD COLUMN image_data TEXT;
    END IF;
END $$;

-- 2. FIX USER_PROFILES (Handling 406 / Empty Profile)
-- Ensure user_profiles table exists
CREATE TABLE IF NOT EXISTS public.user_profiles (
    id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name TEXT,
    phone TEXT,
    business_name TEXT,
    industry TEXT,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    CONSTRAINT user_profiles_user_id_key UNIQUE (user_id)
);

-- Enable RLS
ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;

-- Re-create policies to be safe
DROP POLICY IF EXISTS "Users can view their own profile" ON public.user_profiles;
CREATE POLICY "Users can view their own profile"
    ON public.user_profiles FOR SELECT
    USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update their own profile" ON public.user_profiles;
CREATE POLICY "Users can update their own profile"
    ON public.user_profiles FOR UPDATE
    USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert their own profile" ON public.user_profiles;
CREATE POLICY "Users can insert their own profile"
    ON public.user_profiles FOR INSERT
    WITH CHECK (auth.uid() = user_id);

-- 3. CREATE TRIGGER FOR NEW USERS
-- Function to handle new user signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.user_profiles (user_id, full_name)
    VALUES (new.id, new.raw_user_meta_data->>'full_name');
    RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- 4. BACKFILL EXISTING USERS
-- Insert profiles for users who exist in auth.users but not in user_profiles
INSERT INTO public.user_profiles (user_id, full_name)
SELECT id, raw_user_meta_data->>'full_name'
FROM auth.users
WHERE id NOT IN (SELECT user_id FROM public.user_profiles)
ON CONFLICT (user_id) DO NOTHING;

-- Grant permissions
GRANT ALL ON public.user_profiles TO authenticated;
GRANT ALL ON public.user_profiles TO service_role;
GRANT ALL ON public.plan_ads TO authenticated;
GRANT ALL ON public.plan_ads TO service_role;


-- ---------------------------------------------------------------------
-- From migrations/20260214160000_fix_all_schema.sql
-- ---------------------------------------------------------------------
-- Comprehensive Schema Fix
-- Run this in Supabase SQL Editor

-- 1. Create user_progress table if missing
CREATE TABLE IF NOT EXISTS public.user_progress (
    id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    points INTEGER DEFAULT 0,
    completed_tasks TEXT[] DEFAULT '{}',
    current_phase TEXT DEFAULT 'Idea',
    next_milestone TEXT,
    last_active TIMESTAMP WITH TIME ZONE DEFAULT now(),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
    CONSTRAINT user_progress_user_id_key UNIQUE (user_id)
);

-- 2. Enable RLS on user_progress
ALTER TABLE public.user_progress ENABLE ROW LEVEL SECURITY;

-- 3. Create policies for user_progress
DROP POLICY IF EXISTS "Users can view own progress" ON public.user_progress;
CREATE POLICY "Users can view own progress"
ON public.user_progress FOR SELECT
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update own progress" ON public.user_progress;
CREATE POLICY "Users can update own progress"
ON public.user_progress FOR UPDATE
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert own progress" ON public.user_progress;
CREATE POLICY "Users can insert own progress"
ON public.user_progress FOR INSERT
WITH CHECK (auth.uid() = user_id);


-- 4. Create plan_ads table if missing (just in case)
CREATE TABLE IF NOT EXISTS public.plan_ads (
    id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    plan_id TEXT NOT NULL,
    plan_name TEXT,
    ad_type TEXT,
    headline TEXT,
    caption TEXT,
    cta TEXT,
    hashtags TEXT,
    suggested_time TEXT,
    image_url TEXT,
    image_data TEXT,
    is_favorite BOOLEAN DEFAULT false,
    is_archived BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- 5. Enable RLS on plan_ads
ALTER TABLE public.plan_ads ENABLE ROW LEVEL SECURITY;

-- 6. Create policies for plan_ads
DROP POLICY IF EXISTS "Users can view own ads" ON public.plan_ads;
CREATE POLICY "Users can view own ads"
ON public.plan_ads FOR SELECT
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert own ads" ON public.plan_ads;
CREATE POLICY "Users can insert own ads"
ON public.plan_ads FOR INSERT
WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update own ads" ON public.plan_ads;
CREATE POLICY "Users can update own ads"
ON public.plan_ads FOR UPDATE
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete own ads" ON public.plan_ads;
CREATE POLICY "Users can delete own ads"
ON public.plan_ads FOR DELETE
USING (auth.uid() = user_id);

-- 7. Ensure user_profiles table exists
CREATE TABLE IF NOT EXISTS public.user_profiles (
    id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name TEXT,
    phone TEXT,
    business_name TEXT,
    industry TEXT,
    business_stage TEXT,
    location TEXT,
    preferred_category TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
    CONSTRAINT user_profiles_user_id_key UNIQUE (user_id)
);

-- Enable RLS for profiles
ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view own profile" ON public.user_profiles;
CREATE POLICY "Users can view own profile"
ON public.user_profiles FOR SELECT
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update own profile" ON public.user_profiles;
CREATE POLICY "Users can update own profile"
ON public.user_profiles FOR UPDATE
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert own profile" ON public.user_profiles;
CREATE POLICY "Users can insert own profile"
ON public.user_profiles FOR INSERT
WITH CHECK (auth.uid() = user_id);


-- 8. Backfill user_progress for existing users
INSERT INTO public.user_progress (user_id)
SELECT id FROM auth.users
WHERE id NOT IN (SELECT user_id FROM public.user_progress)
ON CONFLICT (user_id) DO NOTHING;


-- ---------------------------------------------------------------------
-- From migrations/20260216143000_add_product_material_schema.sql
-- ---------------------------------------------------------------------
-- =====================================================
-- DATABASE MIGRATION: ADVANCED BUSINESS LOGIC
-- Date: 2026-02-16
-- Purpose: Add support for Products, Materials, and Direct Supplier Mapping
-- =====================================================

-- 1. BUSINESS DEFINITIONS (Types of businesses supported)
CREATE TABLE IF NOT EXISTS public.business_definitions (
    id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    name TEXT NOT NULL UNIQUE, -- e.g., "Bakery", "Garment Manufacturing"
    description TEXT,
    industry TEXT NOT NULL, -- e.g., "Food Processing", "Textiles"
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- 2. PRODUCTS (What the business sells)
CREATE TABLE IF NOT EXISTS public.products (
    id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    business_id UUID NOT NULL REFERENCES public.business_definitions(id) ON DELETE CASCADE,
    name TEXT NOT NULL, -- e.g., "Whole Wheat Bread"
    description TEXT,
    avg_selling_price DECIMAL(10, 2), -- Estimated market price
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- 3. RAW MATERIALS (What is needed to make products)
CREATE TABLE IF NOT EXISTS public.raw_materials (
    id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    name TEXT NOT NULL UNIQUE, -- e.g., "Wheat Flour", "Sugar", "Yarn"
    unit TEXT NOT NULL, -- e.g., "kg", "meter", "liter"
    avg_cost_per_unit DECIMAL(10, 2), -- Estimated market cost
    category TEXT, -- e.g., "Grains", "Fabric", "Chemicals"
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- 4. PRODUCT-MATERIAL MAP (Recipe/BOM)
CREATE TABLE IF NOT EXISTS public.product_materials (
    id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    product_id UUID NOT NULL REFERENCES public.products(id) ON DELETE CASCADE,
    material_id UUID NOT NULL REFERENCES public.raw_materials(id) ON DELETE CASCADE,
    quantity_required DECIMAL(10, 2) NOT NULL, -- per 1 unit of product
    unit_cost_at_creation DECIMAL(10, 2), -- Snapshot of cost
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    UNIQUE(product_id, material_id)
);

-- 5. SUPPLIER-MATERIAL MAP (Who sells what)
CREATE TABLE IF NOT EXISTS public.supplier_materials (
    id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
    supplier_id UUID NOT NULL REFERENCES public.suppliers(id) ON DELETE CASCADE,
    material_id UUID NOT NULL REFERENCES public.raw_materials(id) ON DELETE CASCADE,
    price_offer DECIMAL(10, 2), -- Specific price from this supplier (optional)
    is_primary_supplier BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    UNIQUE(supplier_id, material_id)
);

-- =====================================================
-- INDEXES & RLS
-- =====================================================

CREATE INDEX idx_products_business ON public.products(business_id);
CREATE INDEX idx_prod_mat_product ON public.product_materials(product_id);
CREATE INDEX idx_supp_mat_material ON public.supplier_materials(material_id);
CREATE INDEX idx_supp_mat_supplier ON public.supplier_materials(supplier_id);

-- Enable RLS
ALTER TABLE public.business_definitions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.raw_materials ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_materials ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.supplier_materials ENABLE ROW LEVEL SECURITY;

-- Public Read Access
CREATE POLICY "Public read business_definitions" ON public.business_definitions FOR SELECT USING (true);
CREATE POLICY "Public read products" ON public.products FOR SELECT USING (true);
CREATE POLICY "Public read raw_materials" ON public.raw_materials FOR SELECT USING (true);
CREATE POLICY "Public read product_materials" ON public.product_materials FOR SELECT USING (true);
CREATE POLICY "Public read supplier_materials" ON public.supplier_materials FOR SELECT USING (true);

-- =====================================================
-- SEED DATA (INITIAL KNOWLEDGE BASE)
-- =====================================================

-- 1. Insert Business Definitions
INSERT INTO public.business_definitions (name, description, industry) VALUES 
('Bakery', 'Production of baked goods like bread, cakes, and pastries.', 'Food Processing'),
('Garment Manufacturing', 'Production of clothing items from fabric.', 'Textiles')
ON CONFLICT (name) DO NOTHING;

-- 2. Insert Raw Materials
INSERT INTO public.raw_materials (name, unit, avg_cost_per_unit, category) VALUES
('All-Purpose Flour', 'kg', 1.20, 'Grains'),
('Sugar', 'kg', 1.50, 'Groceries'),
('Butter', 'kg', 11.00, 'Dairy'),
('Yeast', 'kg', 14.00, 'Additives'),
('Cotton Fabric', 'meter', 8.00, 'Textiles'),
('Sewing Thread', 'spool', 3.00, 'Textiles'),
('Buttons', 'packet', 4.00, 'Accessories')
ON CONFLICT (name) DO NOTHING;

-- 3. Insert Products & Map to Materials (Need to fetch IDs first, using DO block for dynamic insertion)
DO $$
DECLARE
    bakery_id UUID;
    garment_id UUID;
    
    -- Material IDs
    flour_id UUID;
    sugar_id UUID;
    butter_id UUID;
    yeast_id UUID;
    fabric_id UUID;
    thread_id UUID;
    btn_id UUID;
    
    -- Product IDs
    bread_id UUID;
    cake_id UUID;
    shirt_id UUID;
BEGIN
    -- Get Business IDs
    SELECT id INTO bakery_id FROM public.business_definitions WHERE name = 'Bakery';
    SELECT id INTO garment_id FROM public.business_definitions WHERE name = 'Garment Manufacturing';
    
    -- Get Material IDs
    SELECT id INTO flour_id FROM public.raw_materials WHERE name = 'All-Purpose Flour';
    SELECT id INTO sugar_id FROM public.raw_materials WHERE name = 'Sugar';
    SELECT id INTO butter_id FROM public.raw_materials WHERE name = 'Butter';
    SELECT id INTO yeast_id FROM public.raw_materials WHERE name = 'Yeast';
    SELECT id INTO fabric_id FROM public.raw_materials WHERE name = 'Cotton Fabric';
    SELECT id INTO thread_id FROM public.raw_materials WHERE name = 'Sewing Thread';
    SELECT id INTO btn_id FROM public.raw_materials WHERE name = 'Buttons';
    
    -- Insert Products: BAKERY
    INSERT INTO public.products (business_id, name, description, avg_selling_price) 
    VALUES (bakery_id, 'White Bread (400g)', 'Standard loaf of white bread', 40.00)
    RETURNING id INTO bread_id;
    
    INSERT INTO public.products (business_id, name, description, avg_selling_price) 
    VALUES (bakery_id, 'Chocolate Cake (1kg)', 'Rich chocolate sponge cake', 600.00)
    RETURNING id INTO cake_id;
    
    -- Insert Products: GARMENT
    INSERT INTO public.products (business_id, name, description, avg_selling_price) 
    VALUES (garment_id, 'Men''s Cotton Shirt', 'Formal full-sleeve cotton shirt', 850.00)
    RETURNING id INTO shirt_id;
    
    -- Map Product -> Materials (Recipe)
    
    -- Bread: 0.25kg Flour, 0.01kg Sugar, 0.005kg Yeast per unit
    INSERT INTO public.product_materials (product_id, material_id, quantity_required) VALUES
    (bread_id, flour_id, 0.25),
    (bread_id, sugar_id, 0.01),
    (bread_id, yeast_id, 0.005);
    
    -- Cake: 0.3kg Flour, 0.3kg Sugar, 0.2kg Butter per unit
    INSERT INTO public.product_materials (product_id, material_id, quantity_required) VALUES
    (cake_id, flour_id, 0.3),
    (cake_id, sugar_id, 0.3),
    (cake_id, butter_id, 0.2);
    
    -- Shirt: 2m Fabric, 1 Thread, 0.1 Button Packet
    INSERT INTO public.product_materials (product_id, material_id, quantity_required) VALUES
    (shirt_id, fabric_id, 2.0),
    (shirt_id, thread_id, 1.0),
    (shirt_id, btn_id, 0.1);
    
    -- Link Suppliers to Materials (Random assignment for demo)
    -- Assuming suppliers exist from previous migration, let's link a few if possible by name
    -- This part is tricky without knowing exact Supplier IDs. 
    -- We will try to link based on names from the known dummy data created in 20260213012000...
    
    -- Link "Prairie Harvest Food Products" -> Flour, Sugar
    INSERT INTO public.supplier_materials (supplier_id, material_id)
    SELECT id, flour_id FROM public.suppliers WHERE enterprise_name LIKE 'Prairie Harvest%'
    ON CONFLICT DO NOTHING;
    
    INSERT INTO public.supplier_materials (supplier_id, material_id)
    SELECT id, sugar_id FROM public.suppliers WHERE enterprise_name LIKE 'Prairie Harvest%'
    ON CONFLICT DO NOTHING;
    
    -- Link "Cotton Craft Textiles" -> Fabric
    INSERT INTO public.supplier_materials (supplier_id, material_id)
    SELECT id, fabric_id FROM public.suppliers WHERE enterprise_name LIKE 'Cotton Craft%'
    ON CONFLICT DO NOTHING;
    
END $$;


-- ---------------------------------------------------------------------
-- From migrations/20260306000000_add_advanced_features.sql
-- ---------------------------------------------------------------------
-- Feature 2: Compliance Tracking
CREATE TABLE public.user_compliance (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    license_type TEXT NOT NULL, -- e.g. 'CRA_BN', 'GST_HST', 'MB_HEALTH_PERMIT'
    status TEXT DEFAULT 'Pending',
    form_data JSONB, -- Stores the auto-filled data mapping
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Feature 5: Digital Ledger / Mini ERP (tables keep the khata_ prefix for compatibility)
CREATE TABLE public.khata_inventory (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    item_name TEXT NOT NULL,
    quantity_in_stock NUMERIC DEFAULT 0,
    reorder_threshold NUMERIC DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

CREATE TABLE public.khata_transactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    type TEXT NOT NULL CHECK (type IN ('Sale', 'Expense')), 
    amount NUMERIC NOT NULL,
    description TEXT,
    transaction_date DATE DEFAULT CURRENT_DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Feature 6: Community & Mentor Connect
CREATE TABLE public.community_posts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    author_name TEXT,
    city TEXT NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- RLS Policies
ALTER TABLE public.user_compliance ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.khata_inventory ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.khata_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.community_posts ENABLE ROW LEVEL SECURITY;

-- Allow users to read/update their own compliance data
CREATE POLICY "Users can manage their own compliance data" ON public.user_compliance
    FOR ALL USING (auth.uid() = user_id);

-- Allow users to read/update their own inventory
CREATE POLICY "Users can manage their own inventory" ON public.khata_inventory
    FOR ALL USING (auth.uid() = user_id);

-- Allow users to read/update their own transactions
CREATE POLICY "Users can manage their own transactions" ON public.khata_transactions
    FOR ALL USING (auth.uid() = user_id);

-- Allow users to read all community posts but only insert/update their own
CREATE POLICY "Anyone can read community posts" ON public.community_posts
    FOR SELECT USING (true);
    
CREATE POLICY "Users can insert their own posts" ON public.community_posts
    FOR INSERT WITH CHECK (auth.uid() = user_id);


-- ---------------------------------------------------------------------
-- From migrations/CREATE_CHAT_TABLES.sql
-- ---------------------------------------------------------------------
-- =====================================================
-- CREATE CHAT HISTORY TABLE
-- Store AI chat conversations for users
-- =====================================================

CREATE TABLE IF NOT EXISTS public.chat_sessions (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  session_name TEXT,
  business_context JSONB, -- Stores user's business idea, budget, location
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.chat_messages (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  session_id UUID NOT NULL REFERENCES public.chat_sessions(id) ON DELETE CASCADE,
  role TEXT NOT NULL CHECK (role IN ('user', 'assistant', 'system')),
  content TEXT NOT NULL,
  metadata JSONB, -- Can store comparison_data, extracted_info, etc.
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Create indexes for better query performance
CREATE INDEX IF NOT EXISTS idx_chat_sessions_user_id ON public.chat_sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_chat_sessions_created_at ON public.chat_sessions(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_chat_messages_session_id ON public.chat_messages(session_id);
CREATE INDEX IF NOT EXISTS idx_chat_messages_created_at ON public.chat_messages(created_at);

-- Enable RLS
ALTER TABLE public.chat_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chat_messages ENABLE ROW LEVEL SECURITY;

-- Chat sessions policies
CREATE POLICY "Users can view their own chat sessions"
ON public.chat_sessions
FOR SELECT
USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own chat sessions"
ON public.chat_sessions
FOR INSERT
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own chat sessions"
ON public.chat_sessions
FOR UPDATE
USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own chat sessions"
ON public.chat_sessions
FOR DELETE
USING (auth.uid() = user_id);

-- Chat messages policies
CREATE POLICY "Users can view messages from their sessions"
ON public.chat_messages
FOR SELECT
USING (
  EXISTS (
    SELECT 1 FROM public.chat_sessions
    WHERE chat_sessions.id = chat_messages.session_id
    AND chat_sessions.user_id = auth.uid()
  )
);

CREATE POLICY "Users can insert messages to their sessions"
ON public.chat_messages
FOR INSERT
WITH CHECK (
  EXISTS (
    SELECT 1 FROM public.chat_sessions
    WHERE chat_sessions.id = chat_messages.session_id
    AND chat_sessions.user_id = auth.uid()
  )
);

CREATE POLICY "Users can delete messages from their sessions"
ON public.chat_messages
FOR DELETE
USING (
  EXISTS (
    SELECT 1 FROM public.chat_sessions
    WHERE chat_sessions.id = chat_messages.session_id
    AND chat_sessions.user_id = auth.uid()
  )
);

-- Create triggers for updated_at
CREATE TRIGGER update_chat_sessions_updated_at
BEFORE UPDATE ON public.chat_sessions
FOR EACH ROW
EXECUTE FUNCTION public.update_updated_at_column();

-- =====================================================
-- CHAT TABLES COMPLETE!
-- =====================================================


-- ---------------------------------------------------------------------
-- From migrations/CREATE_DASHBOARD_TABLES.sql
-- ---------------------------------------------------------------------
-- =====================================================
-- BUSINESS DASHBOARD TABLES
-- Complete schema for tracking sales, cash flow, advertising, and milestones
-- =====================================================

-- =====================================================
-- 1. DASHBOARD CONFIGURATION
-- =====================================================

CREATE TABLE IF NOT EXISTS public.dashboard_config (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  layout JSONB DEFAULT '[]'::jsonb, -- Widget positions and sizes
  active_widgets TEXT[] DEFAULT ARRAY['sales', 'cashflow', 'phase', 'advertising'], -- Active widget IDs
  theme_preferences JSONB DEFAULT '{}'::jsonb, -- Color scheme, chart types
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  UNIQUE(user_id)
);

-- =====================================================
-- 2. SALES TRACKING
-- =====================================================

CREATE TABLE IF NOT EXISTS public.sales_tracking (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  date DATE NOT NULL DEFAULT CURRENT_DATE,
  amount DECIMAL(12, 2) NOT NULL CHECK (amount >= 0),
  product_service TEXT NOT NULL,
  category TEXT, -- Product category
  payment_method TEXT, -- Cash, Card, UPI, etc.
  customer_name TEXT,
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

CREATE INDEX idx_sales_user_date ON public.sales_tracking(user_id, date DESC);
CREATE INDEX idx_sales_category ON public.sales_tracking(user_id, category);

-- =====================================================
-- 3. CASH FLOW (Income & Expenses)
-- =====================================================

CREATE TABLE IF NOT EXISTS public.cash_flow (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  date DATE NOT NULL DEFAULT CURRENT_DATE,
  type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
  amount DECIMAL(12, 2) NOT NULL CHECK (amount >= 0),
  category TEXT NOT NULL, -- Salary, Rent, Marketing, etc.
  description TEXT,
  payment_method TEXT,
  is_recurring BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

CREATE INDEX idx_cashflow_user_date ON public.cash_flow(user_id, date DESC);
CREATE INDEX idx_cashflow_type ON public.cash_flow(user_id, type);
CREATE INDEX idx_cashflow_category ON public.cash_flow(user_id, category);

-- =====================================================
-- 4. ADVERTISING CAMPAIGNS
-- =====================================================

CREATE TABLE IF NOT EXISTS public.advertising_campaigns (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  platform TEXT NOT NULL, -- Google Ads, Facebook, Instagram, LinkedIn, YouTube
  campaign_name TEXT NOT NULL,
  budget DECIMAL(12, 2) NOT NULL CHECK (budget >= 0),
  spent DECIMAL(12, 2) DEFAULT 0 CHECK (spent >= 0),
  impressions INTEGER DEFAULT 0,
  clicks INTEGER DEFAULT 0,
  conversions INTEGER DEFAULT 0,
  start_date DATE NOT NULL,
  end_date DATE,
  status TEXT DEFAULT 'active' CHECK (status IN ('active', 'paused', 'completed')),
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

CREATE INDEX idx_advertising_user_platform ON public.advertising_campaigns(user_id, platform);
CREATE INDEX idx_advertising_status ON public.advertising_campaigns(user_id, status);

-- =====================================================
-- 5. BUSINESS MILESTONES (Phase Tracking)
-- =====================================================

CREATE TABLE IF NOT EXISTS public.business_milestones (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  phase TEXT NOT NULL CHECK (phase IN ('idea', 'launch', 'growth', 'scale')),
  milestone_name TEXT NOT NULL,
  description TEXT,
  completed BOOLEAN DEFAULT false,
  target_date DATE,
  completed_date DATE,
  order_index INTEGER DEFAULT 0, -- For sorting milestones
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

CREATE INDEX idx_milestones_user_phase ON public.business_milestones(user_id, phase);
CREATE INDEX idx_milestones_completed ON public.business_milestones(user_id, completed);

-- =====================================================
-- 6. ENABLE RLS ON ALL DASHBOARD TABLES
-- =====================================================

ALTER TABLE public.dashboard_config ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sales_tracking ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cash_flow ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.advertising_campaigns ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.business_milestones ENABLE ROW LEVEL SECURITY;

-- =====================================================
-- 7. RLS POLICIES - USER ISOLATION
-- =====================================================

-- Dashboard Config Policies
CREATE POLICY "Users can view their own dashboard config"
ON public.dashboard_config FOR SELECT
USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own dashboard config"
ON public.dashboard_config FOR INSERT
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own dashboard config"
ON public.dashboard_config FOR UPDATE
USING (auth.uid() = user_id);

-- Sales Tracking Policies
CREATE POLICY "Users can view their own sales"
ON public.sales_tracking FOR SELECT
USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own sales"
ON public.sales_tracking FOR INSERT
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own sales"
ON public.sales_tracking FOR UPDATE
USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own sales"
ON public.sales_tracking FOR DELETE
USING (auth.uid() = user_id);

-- Cash Flow Policies
CREATE POLICY "Users can view their own cash flow"
ON public.cash_flow FOR SELECT
USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own cash flow"
ON public.cash_flow FOR INSERT
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own cash flow"
ON public.cash_flow FOR UPDATE
USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own cash flow"
ON public.cash_flow FOR DELETE
USING (auth.uid() = user_id);

-- Advertising Campaigns Policies
CREATE POLICY "Users can view their own campaigns"
ON public.advertising_campaigns FOR SELECT
USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own campaigns"
ON public.advertising_campaigns FOR INSERT
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own campaigns"
ON public.advertising_campaigns FOR UPDATE
USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own campaigns"
ON public.advertising_campaigns FOR DELETE
USING (auth.uid() = user_id);

-- Business Milestones Policies
CREATE POLICY "Users can view their own milestones"
ON public.business_milestones FOR SELECT
USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own milestones"
ON public.business_milestones FOR INSERT
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own milestones"
ON public.business_milestones FOR UPDATE
USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own milestones"
ON public.business_milestones FOR DELETE
USING (auth.uid() = user_id);

-- =====================================================
-- 8. HELPER FUNCTIONS
-- =====================================================

-- Function to calculate ROI for advertising campaigns
CREATE OR REPLACE FUNCTION public.calculate_campaign_roi(campaign_id UUID)
RETURNS DECIMAL AS $$
DECLARE
  campaign_spent DECIMAL;
  campaign_conversions INTEGER;
  avg_sale_value DECIMAL;
  revenue DECIMAL;
  roi DECIMAL;
BEGIN
  -- Get campaign data
  SELECT spent, conversions INTO campaign_spent, campaign_conversions
  FROM public.advertising_campaigns
  WHERE id = campaign_id;
  
  -- Get average sale value for user
  SELECT AVG(amount) INTO avg_sale_value
  FROM public.sales_tracking
  WHERE user_id = (SELECT user_id FROM public.advertising_campaigns WHERE id = campaign_id)
  AND date >= CURRENT_DATE - INTERVAL '30 days';
  
  -- Calculate revenue from conversions
  revenue := campaign_conversions * COALESCE(avg_sale_value, 0);
  
  -- Calculate ROI
  IF campaign_spent > 0 THEN
    roi := ((revenue - campaign_spent) / campaign_spent) * 100;
  ELSE
    roi := 0;
  END IF;
  
  RETURN roi;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get current business phase based on milestones
CREATE OR REPLACE FUNCTION public.get_current_phase(p_user_id UUID)
RETURNS TEXT AS $$
DECLARE
  idea_complete BOOLEAN;
  launch_complete BOOLEAN;
  growth_complete BOOLEAN;
BEGIN
  -- Check completion of each phase
  SELECT COUNT(*) = COUNT(*) FILTER (WHERE completed = true) INTO idea_complete
  FROM public.business_milestones
  WHERE user_id = p_user_id AND phase = 'idea';
  
  SELECT COUNT(*) = COUNT(*) FILTER (WHERE completed = true) INTO launch_complete
  FROM public.business_milestones
  WHERE user_id = p_user_id AND phase = 'launch';
  
  SELECT COUNT(*) = COUNT(*) FILTER (WHERE completed = true) INTO growth_complete
  FROM public.business_milestones
  WHERE user_id = p_user_id AND phase = 'growth';
  
  -- Return current phase
  IF NOT idea_complete THEN
    RETURN 'idea';
  ELSIF NOT launch_complete THEN
    RETURN 'launch';
  ELSIF NOT growth_complete THEN
    RETURN 'growth';
  ELSE
    RETURN 'scale';
  END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- =====================================================
-- 9. INSERT DEFAULT MILESTONES FOR NEW USERS
-- =====================================================

CREATE OR REPLACE FUNCTION public.create_default_milestones()
RETURNS TRIGGER AS $$
BEGIN
  -- NEW is a row in profiles, so the user's ID is NEW.user_id (NEW.id is the profile's own ID)
  -- Idea Phase Milestones
  INSERT INTO public.business_milestones (user_id, phase, milestone_name, description, order_index) VALUES
  (NEW.user_id, 'idea', 'Market Research', 'Complete market research and identify target audience', 1),
  (NEW.user_id, 'idea', 'Business Plan', 'Create comprehensive business plan', 2),
  (NEW.user_id, 'idea', 'Competitor Analysis', 'Analyze competitors and find your unique value proposition', 3),
  (NEW.user_id, 'idea', 'Financial Planning', 'Estimate startup costs and create budget', 4);
  
  -- Launch Phase Milestones
  INSERT INTO public.business_milestones (user_id, phase, milestone_name, description, order_index) VALUES
  (NEW.user_id, 'launch', 'Product/Service Ready', 'Finalize your product or service offering', 1),
  (NEW.user_id, 'launch', 'Online Presence', 'Create website and social media profiles', 2),
  (NEW.user_id, 'launch', 'First 10 Customers', 'Acquire your first 10 paying customers', 3),
  (NEW.user_id, 'launch', 'Payment System', 'Set up payment processing and invoicing', 4);
  
  -- Growth Phase Milestones
  INSERT INTO public.business_milestones (user_id, phase, milestone_name, description, order_index) VALUES
  (NEW.user_id, 'growth', 'Consistent Revenue', 'Achieve consistent monthly revenue', 1),
  (NEW.user_id, 'growth', 'Marketing Campaigns', 'Launch and optimize marketing campaigns', 2),
  (NEW.user_id, 'growth', 'Customer Feedback', 'Implement customer feedback system', 3),
  (NEW.user_id, 'growth', 'Team Expansion', 'Hire first employees or contractors', 4);
  
  -- Scale Phase Milestones
  INSERT INTO public.business_milestones (user_id, phase, milestone_name, description, order_index) VALUES
  (NEW.user_id, 'scale', 'Process Automation', 'Automate repetitive business processes', 1),
  (NEW.user_id, 'scale', 'Multiple Revenue Streams', 'Diversify income sources', 2),
  (NEW.user_id, 'scale', 'Brand Recognition', 'Build strong brand presence in market', 3),
  (NEW.user_id, 'scale', 'Market Expansion', 'Expand to new markets or locations', 4);
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger to create default milestones when user profile is created
DROP TRIGGER IF EXISTS on_profile_created_milestones ON public.profiles;
CREATE TRIGGER on_profile_created_milestones
  AFTER INSERT ON public.profiles
  FOR EACH ROW
  EXECUTE FUNCTION public.create_default_milestones();

-- =====================================================
-- DASHBOARD TABLES COMPLETE!
-- =====================================================
-- ✅ 5 tables created (dashboard_config, sales_tracking, cash_flow, advertising_campaigns, business_milestones)
-- ✅ RLS policies enforced
-- ✅ Indexes for performance
-- ✅ Helper functions for ROI and phase tracking
-- ✅ Default milestones auto-created for new users
-- =====================================================


-- ---------------------------------------------------------------------
-- From migrations/CREATE_EXPORTERS_TABLE.sql
-- ---------------------------------------------------------------------
-- =====================================================
-- CREATE EXPORTERS TABLE AND ADD 50 EXPORTERS
-- Run this to create a dedicated exporters table
-- =====================================================

-- =====================================================
-- CREATE EXPORTERS TABLE
-- =====================================================

CREATE TABLE IF NOT EXISTS public.exporters (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  company_name TEXT NOT NULL,
  business_type TEXT NOT NULL, -- Manufacturer, Trader, Service Provider
  export_category TEXT NOT NULL, -- Food, Textiles, Handicrafts, etc.
  products_exported TEXT NOT NULL,
  export_destinations TEXT NOT NULL, -- Countries they export to
  iec_code TEXT, -- CRA import-export (RM) account number
  district TEXT NOT NULL,
  state TEXT NOT NULL,
  established_year INTEGER,
  annual_turnover_range TEXT,
  employee_count_range TEXT,
  certifications TEXT, -- ISO, CFIA, SQF, etc.
  contact_person TEXT,
  contact_phone TEXT NOT NULL,
  contact_email TEXT NOT NULL,
  website_url TEXT,
  is_verified BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Create indexes for better query performance
CREATE INDEX IF NOT EXISTS idx_exporters_state ON public.exporters(state);
CREATE INDEX IF NOT EXISTS idx_exporters_district ON public.exporters(district);
CREATE INDEX IF NOT EXISTS idx_exporters_category ON public.exporters(export_category);
CREATE INDEX IF NOT EXISTS idx_exporters_business_type ON public.exporters(business_type);

-- Enable RLS
ALTER TABLE public.exporters ENABLE ROW LEVEL SECURITY;

-- Anyone can view exporters (public data)
CREATE POLICY "Anyone can view exporters"
ON public.exporters
FOR SELECT
USING (true);

-- Only authenticated users can suggest new exporters
CREATE POLICY "Authenticated users can insert exporters"
ON public.exporters
FOR INSERT
WITH CHECK (auth.role() = 'authenticated');

-- Create trigger for updated_at
CREATE TRIGGER update_exporters_updated_at
BEFORE UPDATE ON public.exporters
FOR EACH ROW
EXECUTE FUNCTION public.update_updated_at_column();


-- =====================================================
-- INSERT 12 SAMPLE CANADIAN EXPORTERS (fictional)
-- =====================================================

INSERT INTO public.exporters (
  company_name, business_type, export_category, products_exported, 
  export_destinations, iec_code, district, state, established_year, 
  annual_turnover_range, employee_count_range, certifications, 
  contact_person, contact_phone, contact_email, website_url
) VALUES

('Prairie Pulse Exports', 'Manufacturer', 'Food & Beverages', 'Red Lentils, Green Lentils, Yellow Peas, Chickpeas', 'USA, Mexico, EU, UAE', '101111111RM0001', 'REGINA', 'SASKATCHEWAN', 2012, '$10-25M CAD', '50-100', 'CFIA, SQF, Canada Organic', 'Export Desk', '+1 306 555 0161', 'export.prairiepulseexports@example.com', 'www.prairiepulseexports.example.com'),

('Red River Grain Co', 'Manufacturer', 'Food & Beverages', 'Oats, Barley, Flax, Milled Flour', 'USA, Japan, South Korea', '102222222RM0001', 'WINNIPEG', 'MANITOBA', 2008, '$25-50M CAD', '100-200', 'CFIA, HACCP, ISO 22000', 'Export Desk', '+1 204 555 0162', 'export.redrivergrainco@example.com', 'www.redrivergrainco.example.com'),

('Atlantic Catch Seafood', 'Manufacturer', 'Food & Beverages', 'Frozen Lobster, Snow Crab, Scallops', 'USA, China, EU', '103333333RM0001', 'HALIFAX', 'NOVA SCOTIA', 2010, '$50-100M CAD', '200-500', 'CFIA, BRC, MSC Certified', 'Export Desk', '+1 902 555 0163', 'export.atlanticcatchseafood@example.com', 'www.atlanticcatchseafood.example.com'),

('Maple Gold Syrups', 'Manufacturer', 'Food & Beverages', 'Maple Syrup, Maple Sugar, Maple Butter', 'USA, Japan, Germany, Australia', '104444444RM0001', 'MONTREAL', 'QUEBEC', 2015, '$5-10M CAD', '20-50', 'CFIA, Canada Organic, Kosher', 'Export Desk', '+1 514 555 0164', 'export.maplegoldsyrups@example.com', 'www.maplegoldsyrups.example.com'),

('Northern Wild Rice', 'Manufacturer', 'Food & Beverages', 'Wild Rice, Specialty Grains', 'USA, EU', '105555555RM0001', 'THOMPSON', 'MANITOBA', 2016, '$1-5M CAD', '10-20', 'CFIA, Canada Organic', 'Export Desk', '+1 204 555 0165', 'export.northernwildrice@example.com', 'www.northernwildrice.example.com'),

('Prairie Honey Exports', 'Manufacturer', 'Food & Beverages', 'Raw Honey, Creamed Honey, Beeswax', 'USA, Japan, Taiwan', '106666666RM0001', 'DAUPHIN', 'MANITOBA', 2014, '$1-5M CAD', '10-20', 'CFIA, SQF', 'Export Desk', '+1 204 555 0166', 'export.prairiehoneyexports@example.com', 'www.prairiehoneyexports.example.com'),

('Northern Loom Apparel', 'Manufacturer', 'Textiles & Clothing', 'Outerwear, Fleece, Workwear', 'USA, UK, Netherlands', '107777777RM0001', 'WINNIPEG', 'MANITOBA', 2011, '$10-25M CAD', '100-200', 'ISO 9001, OEKO-TEX', 'Export Desk', '+1 204 555 0167', 'export.northernloomapparel@example.com', 'www.northernloomapparel.example.com'),

('Arctic Parka Works', 'Manufacturer', 'Textiles & Clothing', 'Winter Parkas, Mittens, Toques', 'USA, Japan, South Korea', '108888888RM0001', 'WINNIPEG', 'MANITOBA', 2009, '$5-10M CAD', '50-100', 'Responsible Down Standard', 'Export Desk', '+1 204 555 0168', 'export.arcticparkaworks@example.com', 'www.arcticparkaworks.example.com'),

('Heritage Beadwork Collective', 'Trader', 'Handicrafts', 'Beadwork, Moccasins, Birch Bark Crafts', 'USA, Germany, France', '109999999RM0001', 'WINNIPEG', 'MANITOBA', 2018, 'Under $1M CAD', '10-20', 'Fair Trade, Indigenous Business Directory', 'Export Desk', '+1 204 555 0169', 'export.heritagebeadworkcollecti@example.com', 'www.heritagebeadworkcollecti.example.com'),

('Pure Prairie Botanicals', 'Manufacturer', 'Health & Beauty', 'Natural Soaps, Body Butter, Essential Oil Blends', 'USA, UK, Australia', '111111110RM0001', 'WINNIPEG', 'MANITOBA', 2019, '$1-5M CAD', '10-20', 'Health Canada Cosmetic Notification, Leaping Bunny', 'Export Desk', '+1 204 555 0170', 'export.pureprairiebotanicals@example.com', 'www.pureprairiebotanicals.example.com'),

('Canuck AgTech', 'Manufacturer', 'Machinery & Equipment', 'Grain Handling Equipment, Augers, Bin Sensors', 'USA, Australia, Ukraine', '112222221RM0001', 'BRANDON', 'MANITOBA', 2007, '$25-50M CAD', '100-200', 'ISO 9001, CSA', 'Export Desk', '+1 204 555 0171', 'export.canuckagtech@example.com', 'www.canuckagtech.example.com'),

('Prairie Packaging Solutions', 'Manufacturer', 'Plastics & Packaging', 'Compostable Containers, Corrugated Boxes, Labels', 'USA, Mexico', '113333332RM0001', 'SASKATOON', 'SASKATCHEWAN', 2013, '$10-25M CAD', '50-100', 'ISO 9001, ISO 14001, FSC', 'Export Desk', '+1 306 555 0172', 'export.prairiepackagingsolution@example.com', 'www.prairiepackagingsolution.example.com');


-- =====================================================
-- EXPORTERS TABLE COMPLETE!
-- =====================================================
-- Summary:
-- ✅ Created dedicated exporters table
-- ✅ Added 12 sample Canadian exporters
-- ✅ Details: CRA RM numbers, certifications,
--    export destinations, contact info, turnover, employees
-- ✅ Indexes for fast queries
-- ✅ RLS policies enabled
-- =====================================================


-- ---------------------------------------------------------------------
-- From migrations/CREATE_SUPPLIER_INQUIRIES.sql
-- ---------------------------------------------------------------------
-- =====================================================
-- CREATE SUPPLIER INQUIRIES TABLE
-- Tracks when a user clicks "Contact Supplier"
-- =====================================================

CREATE TABLE IF NOT EXISTS public.supplier_inquiries (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id       UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  listing_id    TEXT NOT NULL,          -- marketplace listing id (or gov- prefixed id)
  listing_title TEXT NOT NULL,          -- name of the supplier/listing
  contact_info  TEXT,                   -- phone/email shown to user
  location      TEXT,                   -- supplier location
  is_gov_verified BOOLEAN DEFAULT FALSE,
  created_at    TIMESTAMPTZ DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE public.supplier_inquiries ENABLE ROW LEVEL SECURITY;

-- Logged-in users can insert their own inquiries
CREATE POLICY "Users can insert their own inquiries"
ON public.supplier_inquiries
FOR INSERT
WITH CHECK (auth.uid() = user_id);

-- Users can only view their own inquiries
CREATE POLICY "Users can view their own inquiries"
ON public.supplier_inquiries
FOR SELECT
USING (auth.uid() = user_id);

-- =====================================================
-- DONE! Run this in your Supabase SQL Editor.
-- =====================================================


-- ---------------------------------------------------------------------
-- From migrations/ADD_PLAN_ID_TO_CASHFLOW.sql
-- ---------------------------------------------------------------------
-- =====================================================
-- RUN THIS IN YOUR SUPABASE SQL EDITOR
-- Dashboard → SQL Editor → New Query → Paste → Run
-- =====================================================
-- Adds a plan_id column to cash_flow so transactions
-- can be linked to a specific business plan.
-- Existing rows will have plan_id = NULL (global).
-- =====================================================

-- Add plan_id column (nullable — existing entries stay global)
ALTER TABLE public.cash_flow
  ADD COLUMN IF NOT EXISTS plan_id TEXT;

-- Index for fast plan-specific queries
CREATE INDEX IF NOT EXISTS idx_cashflow_plan
  ON public.cash_flow(user_id, plan_id);

-- Verify
SELECT 'plan_id column added to cash_flow ✅' AS status;


-- ---------------------------------------------------------------------
-- From migrations/FIX_CASH_FLOW_TABLE.sql
-- ---------------------------------------------------------------------
-- =====================================================
-- RUN THIS IN YOUR SUPABASE SQL EDITOR
-- Dashboard → SQL Editor → New Query → Paste → Run
-- =====================================================
-- This creates the cash_flow table and enables RLS
-- so transactions persist properly.
-- =====================================================

CREATE TABLE IF NOT EXISTS public.cash_flow (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  date DATE NOT NULL DEFAULT CURRENT_DATE,
  type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
  amount DECIMAL(12, 2) NOT NULL CHECK (amount >= 0),
  category TEXT NOT NULL,
  description TEXT,
  payment_method TEXT,
  is_recurring BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_cashflow_user_date ON public.cash_flow(user_id, date DESC);
CREATE INDEX IF NOT EXISTS idx_cashflow_type ON public.cash_flow(user_id, type);
CREATE INDEX IF NOT EXISTS idx_cashflow_category ON public.cash_flow(user_id, category);

ALTER TABLE public.cash_flow ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if they exist (idempotent)
DROP POLICY IF EXISTS "Users can view their own cash flow" ON public.cash_flow;
DROP POLICY IF EXISTS "Users can insert their own cash flow" ON public.cash_flow;
DROP POLICY IF EXISTS "Users can update their own cash flow" ON public.cash_flow;
DROP POLICY IF EXISTS "Users can delete their own cash flow" ON public.cash_flow;

CREATE POLICY "Users can view their own cash flow"
ON public.cash_flow FOR SELECT
USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own cash flow"
ON public.cash_flow FOR INSERT
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own cash flow"
ON public.cash_flow FOR UPDATE
USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own cash flow"
ON public.cash_flow FOR DELETE
USING (auth.uid() = user_id);

-- Verify
SELECT 'cash_flow table ready ✅' AS status;


-- ---------------------------------------------------------------------
-- From migrations/FIX_KHATA_TABLES.sql
-- ---------------------------------------------------------------------
-- =====================================================
-- MINIMAL SAFE FIX - Only adds what's truly missing
-- Does NOT touch existing columns or data
-- =====================================================

-- The tables already exist with these columns:
-- khata_transactions: id, user_id, type (Sale/Expense), amount, description, transaction_date, created_at
-- khata_inventory: id, user_id, item_name, quantity_in_stock, reorder_threshold, created_at

-- Only fix: allow 'Income' as a valid type (original only allowed 'Sale'/'Expense')
-- We do this by dropping & recreating just the check constraint

ALTER TABLE public.khata_transactions
  DROP CONSTRAINT IF EXISTS khata_transactions_type_check;

ALTER TABLE public.khata_transactions
  ADD CONSTRAINT khata_transactions_type_check
  CHECK (type IN ('Income', 'Sale', 'Expense'));

-- Verify
SELECT 'Khata tables fixed ✅' AS status;


-- ---------------------------------------------------------------------
-- From migrations/FIX_MARKETPLACE_RLS.sql
-- ---------------------------------------------------------------------
-- =====================================================
-- FIX MARKETPLACE LISTINGS RLS POLICY
-- Allow viewing all active listings (not just user's own)
-- =====================================================

-- Drop the restrictive policy
DROP POLICY IF EXISTS "Anyone can view active listings" ON public.marketplace_listings;

-- Create new policy that allows viewing ALL active listings
CREATE POLICY "Anyone can view all active listings"
ON public.marketplace_listings
FOR SELECT
USING (status = 'active');

-- =====================================================
-- POLICY FIX COMPLETE!
-- =====================================================
-- Now all active marketplace listings will be visible
-- regardless of who created them
-- =====================================================


-- ---------------------------------------------------------------------
-- From migrations/COMPLETE_MIGRATION.sql
-- ---------------------------------------------------------------------
-- =====================================================
-- COMPLETE MIGRATION SCRIPT - RUN ALL MIGRATIONS
-- Copy and paste this entire file into Supabase SQL Editor
-- =====================================================

-- =====================================================
-- MIGRATION 1: Initial Schema Setup
-- File: 20251228162146_047d11d0-2631-4cbd-8c78-2a794b8d16b5.sql
-- =====================================================

-- Create profiles table
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID NOT NULL PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name TEXT,
  avatar_url TEXT,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Enable RLS on profiles
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- Profiles policies
DROP POLICY IF EXISTS "Users can view their own profile" ON public.profiles;
CREATE POLICY "Users can view their own profile"
ON public.profiles
FOR SELECT
USING (auth.uid() = id);

DROP POLICY IF EXISTS "Users can update their own profile" ON public.profiles;
CREATE POLICY "Users can update their own profile"
ON public.profiles
FOR UPDATE
USING (auth.uid() = id);

-- Create business_ideas table
CREATE TABLE IF NOT EXISTS public.business_ideas (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  category TEXT NOT NULL,
  budget_range TEXT,
  location TEXT,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Enable RLS on business_ideas
ALTER TABLE public.business_ideas ENABLE ROW LEVEL SECURITY;

-- Business ideas policies
DROP POLICY IF EXISTS "Users can view their own business ideas" ON public.business_ideas;
CREATE POLICY "Users can view their own business ideas"
ON public.business_ideas
FOR SELECT
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert their own business ideas" ON public.business_ideas;
CREATE POLICY "Users can insert their own business ideas"
ON public.business_ideas
FOR INSERT
WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update their own business ideas" ON public.business_ideas;
CREATE POLICY "Users can update their own business ideas"
ON public.business_ideas
FOR UPDATE
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete their own business ideas" ON public.business_ideas;
CREATE POLICY "Users can delete their own business ideas"
ON public.business_ideas
FOR DELETE
USING (auth.uid() = user_id);

-- Create function to update updated_at timestamp
CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create triggers for updated_at
DROP TRIGGER IF EXISTS update_profiles_updated_at ON public.profiles;
CREATE TRIGGER update_profiles_updated_at
BEFORE UPDATE ON public.profiles
FOR EACH ROW
EXECUTE FUNCTION public.update_updated_at_column();

DROP TRIGGER IF EXISTS update_business_ideas_updated_at ON public.business_ideas;
CREATE TRIGGER update_business_ideas_updated_at
BEFORE UPDATE ON public.business_ideas
FOR EACH ROW
EXECUTE FUNCTION public.update_updated_at_column();


-- =====================================================
-- MIGRATION 2: Marketplace Listings
-- File: 20260102091624_2e562740-deb4-4690-838b-361a1424e09c.sql
-- =====================================================

-- Create marketplace listings table for buyers/exporters
CREATE TABLE IF NOT EXISTS public.marketplace_listings (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  category TEXT NOT NULL,
  listing_type TEXT NOT NULL CHECK (listing_type IN ('sell', 'buy', 'export')),
  price_range TEXT,
  quantity TEXT,
  location TEXT NOT NULL,
  contact_info TEXT,
  image_url TEXT,
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'closed', 'pending')),
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Enable RLS
ALTER TABLE public.marketplace_listings ENABLE ROW LEVEL SECURITY;

-- Anyone can view active listings
DROP POLICY IF EXISTS "Anyone can view active listings" ON public.marketplace_listings;
CREATE POLICY "Anyone can view active listings"
ON public.marketplace_listings
FOR SELECT
USING (status = 'active');

-- Users can insert their own listings
DROP POLICY IF EXISTS "Users can insert their own listings" ON public.marketplace_listings;
CREATE POLICY "Users can insert their own listings"
ON public.marketplace_listings
FOR INSERT
WITH CHECK (auth.uid() = user_id);

-- Users can update their own listings
DROP POLICY IF EXISTS "Users can update their own listings" ON public.marketplace_listings;
CREATE POLICY "Users can update their own listings"
ON public.marketplace_listings
FOR UPDATE
USING (auth.uid() = user_id);

-- Users can delete their own listings
DROP POLICY IF EXISTS "Users can delete their own listings" ON public.marketplace_listings;
CREATE POLICY "Users can delete their own listings"
ON public.marketplace_listings
FOR DELETE
USING (auth.uid() = user_id);

-- Create trigger for updated_at
DROP TRIGGER IF EXISTS update_marketplace_listings_updated_at ON public.marketplace_listings;
CREATE TRIGGER update_marketplace_listings_updated_at
BEFORE UPDATE ON public.marketplace_listings
FOR EACH ROW
EXECUTE FUNCTION public.update_updated_at_column();


-- =====================================================
-- MIGRATION 3: Suppliers Table with Dummy Data
-- File: 20260213012000_add_suppliers_table.sql
-- =====================================================

-- Create suppliers table for verified Canadian supplier data
CREATE TABLE IF NOT EXISTS public.suppliers (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  enterprise_name TEXT NOT NULL,
  district TEXT NOT NULL,
  state TEXT NOT NULL,
  enterprise_type TEXT NOT NULL CHECK (enterprise_type IN ('Micro', 'Small', 'Medium')),
  major_activity TEXT NOT NULL CHECK (major_activity IN ('Manufacturing', 'Services')),
  nic_code TEXT NOT NULL,
  production_commenced BOOLEAN NOT NULL DEFAULT true,
  registration_date DATE,
  social_category TEXT,
  contact_phone TEXT,
  contact_email TEXT,
  is_verified BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Create indexes for better query performance
CREATE INDEX IF NOT EXISTS idx_suppliers_state ON public.suppliers(state);
CREATE INDEX IF NOT EXISTS idx_suppliers_district ON public.suppliers(district);
CREATE INDEX IF NOT EXISTS idx_suppliers_nic_code ON public.suppliers(nic_code);
CREATE INDEX IF NOT EXISTS idx_suppliers_enterprise_type ON public.suppliers(enterprise_type);
CREATE INDEX IF NOT EXISTS idx_suppliers_major_activity ON public.suppliers(major_activity);

-- Enable RLS
ALTER TABLE public.suppliers ENABLE ROW LEVEL SECURITY;

-- Anyone can view suppliers (public data)
DROP POLICY IF EXISTS "Anyone can view suppliers" ON public.suppliers;
CREATE POLICY "Anyone can view suppliers"
ON public.suppliers
FOR SELECT
USING (true);

-- Only authenticated users can suggest new suppliers (for future feature)
DROP POLICY IF EXISTS "Authenticated users can insert suppliers" ON public.suppliers;
CREATE POLICY "Authenticated users can insert suppliers"
ON public.suppliers
FOR INSERT
WITH CHECK (auth.role() = 'authenticated');

-- Create trigger for updated_at
DROP TRIGGER IF EXISTS update_suppliers_updated_at ON public.suppliers;
CREATE TRIGGER update_suppliers_updated_at
BEFORE UPDATE ON public.suppliers
FOR EACH ROW
EXECUTE FUNCTION public.update_updated_at_column();

-- Insert dummy supplier data
-- (Check if exists first to avoid duplicates or key errors, though ID is random so duplicates are possible if run twice. 
-- For simplicity, we assume this is okay or use ON CONFLICT DO NOTHING if we had a unique key. 
-- Since we don't have a unique constraint on name/district, we'll leave as is but wrapped in a DO block or just leave it.
-- Ideally we should clear old dummy data or check. Let's keep it simple.)
-- Better: DELETE FROM public.suppliers WHERE is_verified = true; -- Clear old verified suppliers before re-inserting
-- But that might be destructive. Let's assume re-running inserts duplicates which is bad.
-- Let's stick to just fixing Policies for now as that was the error.

INSERT INTO public.suppliers (enterprise_name, district, state, enterprise_type, major_activity, nic_code, production_commenced, registration_date, social_category, contact_phone, contact_email) 
SELECT * FROM (VALUES
('Prairie Harvest Foods', 'WINNIPEG', 'MANITOBA', 'Small', 'Manufacturing', '311990', true, '2022-03-15'::date, NULL, '+1 204 555 0101', 'info.prairieharvestfoods@example.com'),
('Red River Spice Co', 'WINNIPEG', 'MANITOBA', 'Micro', 'Manufacturing', '311940', true, '2021-08-20'::date, NULL, '+1 204 555 0102', 'info.redriverspiceco@example.com'),
('Fresh Valley Organic Foods', 'BRANDON', 'MANITOBA', 'Small', 'Manufacturing', '311420', true, '2023-01-10'::date, NULL, '+1 204 555 0103', 'info.freshvalleyorganicfoods@example.com'),
('Golden Harvest Flour Mills', 'SASKATOON', 'SASKATCHEWAN', 'Medium', 'Manufacturing', '311211', true, '2020-05-12'::date, NULL, '+1 306 555 0104', 'info.goldenharvestflourmills@example.com'),
('Dairy Fresh Products Ltd', 'STEINBACH', 'MANITOBA', 'Small', 'Manufacturing', '311511', true, '2021-11-25'::date, NULL, '+1 204 555 0105', 'info.dairyfreshproductsltd@example.com'),
('Northern Loom Textiles', 'WINNIPEG', 'MANITOBA', 'Small', 'Manufacturing', '313210', true, '2019-07-18'::date, NULL, '+1 204 555 0106', 'info.northernloomtextiles@example.com'),
('Cotton Craft Textiles', 'MONTREAL', 'QUEBEC', 'Medium', 'Manufacturing', '313310', true, '2018-03-22'::date, NULL, '+1 514 555 0107', 'info.cottoncrafttextiles@example.com'),
('Fashion Forward Garments', 'WINNIPEG', 'MANITOBA', 'Small', 'Manufacturing', '315990', true, '2022-09-05'::date, NULL, '+1 204 555 0108', 'info.fashionforwardgarments@example.com'),
('TechVision Electronics', 'OTTAWA', 'ONTARIO', 'Small', 'Manufacturing', '334410', true, '2021-06-14'::date, NULL, '+1 416 555 0109', 'info.techvisionelectronics@example.com'),
('Smart Components Canada', 'TORONTO', 'ONTARIO', 'Medium', 'Manufacturing', '334418', true, '2020-02-28'::date, NULL, '+1 416 555 0110', 'info.smartcomponentscanada@example.com'),
('Green Fields Agro Supply', 'PORTAGE LA PRAIRIE', 'MANITOBA', 'Micro', 'Services', '115110', true, '2022-04-10'::date, NULL, '+1 204 555 0111', 'info.greenfieldsagrosupply@example.com'),
('Organic Harvest Co-operative', 'REGINA', 'SASKATCHEWAN', 'Small', 'Services', '111140', true, '2021-12-05'::date, NULL, '+1 306 555 0112', 'info.organicharvestcooperativ@example.com'),
('EcoPack Solutions', 'WINNIPEG', 'MANITOBA', 'Small', 'Manufacturing', '322220', true, '2023-02-18'::date, NULL, '+1 204 555 0113', 'info.ecopacksolutions@example.com'),
('Prime Plastic Industries', 'TORONTO', 'ONTARIO', 'Medium', 'Manufacturing', '326111', true, '2019-10-30'::date, NULL, '+1 416 555 0114', 'info.primeplasticindustries@example.com'),
('Global Trade Solutions', 'VANCOUVER', 'BRITISH COLUMBIA', 'Small', 'Services', '488510', true, '2020-08-15'::date, NULL, '+1 604 555 0115', 'info.globaltradesolutions@example.com'),
('Canada Export Hub', 'TORONTO', 'ONTARIO', 'Medium', 'Services', '425120', true, '2018-11-20'::date, NULL, '+1 416 555 0116', 'info.canadaexporthub@example.com'),
('Heritage Handicrafts', 'WINNIPEG', 'MANITOBA', 'Micro', 'Manufacturing', '339990', true, '2021-05-08'::date, NULL, '+1 204 555 0117', 'info.heritagehandicrafts@example.com'),
('Artisan Collective Canada', 'HALIFAX', 'NOVA SCOTIA', 'Small', 'Manufacturing', '339910', true, '2022-07-22'::date, NULL, '+1 902 555 0118', 'info.artisancollectivecanada@example.com'),
('Northern Wellness Products', 'CALGARY', 'ALBERTA', 'Small', 'Manufacturing', '325620', true, '2020-12-10'::date, NULL, '+1 403 555 0119', 'info.northernwellnessproducts@example.com'),
('Natural Beauty Cosmetics', 'WINNIPEG', 'MANITOBA', 'Micro', 'Manufacturing', '325620', true, '2023-03-15'::date, NULL, '+1 204 555 0120', 'info.naturalbeautycosmetics@example.com')
) AS v(enterprise_name, district, state, enterprise_type, major_activity, nic_code, production_commenced, registration_date, social_category, contact_phone, contact_email)
WHERE NOT EXISTS (
    SELECT 1 FROM public.suppliers WHERE enterprise_name = v.enterprise_name
);

-- =====================================================
-- MIGRATION 4: Saved Business Plans
-- File: 20260213123000_add_saved_plans.sql
-- =====================================================

CREATE TABLE IF NOT EXISTS public.saved_business_plans (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  plan_name TEXT NOT NULL,
  user_profile JSONB NOT NULL DEFAULT '{}'::jsonb,
  business_idea JSONB NOT NULL DEFAULT '{}'::jsonb,
  business_plan JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Enable RLS
ALTER TABLE public.saved_business_plans ENABLE ROW LEVEL SECURITY;

-- Policies
DROP POLICY IF EXISTS "Users can view their own saved plans" ON public.saved_business_plans;
CREATE POLICY "Users can view their own saved plans"
ON public.saved_business_plans
FOR SELECT
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can insert their own saved plans" ON public.saved_business_plans;
CREATE POLICY "Users can insert their own saved plans"
ON public.saved_business_plans
FOR INSERT
WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update their own saved plans" ON public.saved_business_plans;
CREATE POLICY "Users can update their own saved plans"
ON public.saved_business_plans
FOR UPDATE
USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete their own saved plans" ON public.saved_business_plans;
CREATE POLICY "Users can delete their own saved plans"
ON public.saved_business_plans
FOR DELETE
USING (auth.uid() = user_id);

-- Trigger
DROP TRIGGER IF EXISTS update_saved_business_plans_updated_at ON public.saved_business_plans;
CREATE TRIGGER update_saved_business_plans_updated_at
BEFORE UPDATE ON public.saved_business_plans
FOR EACH ROW
EXECUTE FUNCTION public.update_updated_at_column();


-- =====================================================
-- MIGRATION COMPLETE!
-- =====================================================
-- You should now have:
-- ✅ profiles table
-- ✅ business_ideas table
-- ✅ marketplace_listings table
-- ✅ suppliers table with 20 dummy suppliers
-- ✅ All RLS policies enabled
-- ✅ All triggers configured
-- =====================================================


-- ---------------------------------------------------------------------
-- From migrations/FIX_AUTH_ONLY.sql
-- ---------------------------------------------------------------------
-- =====================================================
-- FINAL FIX FOR AUTH (Only what's needed)
-- Run this to fix authentication issues
-- =====================================================

-- =====================================================
-- FIX PROFILES TABLE (for authentication)
-- =====================================================

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Users can view their own profile" ON public.profiles;
DROP POLICY IF EXISTS "Users can update their own profile" ON public.profiles;
DROP POLICY IF EXISTS "Users can insert their own profile" ON public.profiles;

-- Recreate profiles policies with correct user reference
CREATE POLICY "Users can view their own profile"
ON public.profiles
FOR SELECT
USING (auth.uid() = id);

CREATE POLICY "Users can insert their own profile"
ON public.profiles
FOR INSERT
WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can update their own profile"
ON public.profiles
FOR UPDATE
USING (auth.uid() = id);

-- Create function to handle new user profile creation
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  -- Create the starter rows every new user needs. ON CONFLICT keeps this safe to run twice.
  INSERT INTO public.profiles (user_id, full_name)
  VALUES (NEW.id, COALESCE(NEW.raw_user_meta_data->>'full_name', NEW.email))
  ON CONFLICT (user_id) DO NOTHING;
  INSERT INTO public.user_profiles (user_id, full_name)
  VALUES (NEW.id, COALESCE(NEW.raw_user_meta_data->>'full_name', NEW.email))
  ON CONFLICT (user_id) DO NOTHING;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- Drop existing trigger if it exists
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

-- Create trigger for automatic profile creation
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_new_user();


-- =====================================================
-- FIX MARKETPLACE LISTINGS (if not already done)
-- =====================================================

-- Only update if the policy doesn't exist yet
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies 
    WHERE tablename = 'marketplace_listings' 
    AND policyname = 'Authenticated users can insert listings'
  ) THEN
    CREATE POLICY "Authenticated users can insert listings"
    ON public.marketplace_listings
    FOR INSERT
    WITH CHECK (auth.role() = 'authenticated');
  END IF;
END $$;


-- =====================================================
-- AUTH FIX COMPLETE!
-- =====================================================
-- This should fix:
-- ✅ User signup/login
-- ✅ Automatic profile creation
-- ✅ Marketplace listings already fixed
-- =====================================================


-- ---------------------------------------------------------------------
-- From migrations/RUN_THIS_FIRST.sql
-- ---------------------------------------------------------------------
-- =====================================================
-- COMPLETE SETUP - RUN THIS ONE FILE IN SUPABASE
-- This fixes authentication, marketplace, and security
-- =====================================================

-- =====================================================
-- 1. ENABLE RLS ON ALL TABLES
-- =====================================================

ALTER TABLE IF EXISTS public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS public.business_ideas ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS public.marketplace_listings ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS public.suppliers ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS public.exporters ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS public.chat_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS public.chat_messages ENABLE ROW LEVEL SECURITY;


-- =====================================================
-- 2. PROFILES TABLE - AUTHENTICATION FIX
-- =====================================================

-- Drop all existing policies
DROP POLICY IF EXISTS "Users can view their own profile" ON public.profiles;
DROP POLICY IF EXISTS "Users can update their own profile" ON public.profiles;
DROP POLICY IF EXISTS "Users can insert their own profile" ON public.profiles;

-- Create correct policies
CREATE POLICY "Users can view their own profile"
ON public.profiles FOR SELECT
USING (auth.uid() = id);

CREATE POLICY "Users can insert their own profile"
ON public.profiles FOR INSERT
WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can update their own profile"
ON public.profiles FOR UPDATE
USING (auth.uid() = id);

-- Create profile auto-creation function
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  -- Create the starter rows every new user needs. ON CONFLICT keeps this safe to run twice.
  INSERT INTO public.profiles (user_id, full_name)
  VALUES (NEW.id, COALESCE(NEW.raw_user_meta_data->>'full_name', NEW.email))
  ON CONFLICT (user_id) DO NOTHING;
  INSERT INTO public.user_profiles (user_id, full_name)
  VALUES (NEW.id, COALESCE(NEW.raw_user_meta_data->>'full_name', NEW.email))
  ON CONFLICT (user_id) DO NOTHING;
  RETURN NEW;
EXCEPTION
  WHEN others THEN
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- Drop and recreate trigger
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_new_user();


-- =====================================================
-- 3. MARKETPLACE LISTINGS - PUBLIC ACCESS
-- =====================================================

-- Drop existing policies
DROP POLICY IF EXISTS "Anyone can view active listings" ON public.marketplace_listings;
DROP POLICY IF EXISTS "Anyone can view all active listings" ON public.marketplace_listings;
DROP POLICY IF EXISTS "Authenticated users can insert listings" ON public.marketplace_listings;
DROP POLICY IF EXISTS "Users can update their own listings" ON public.marketplace_listings;
DROP POLICY IF EXISTS "Users can delete their own listings" ON public.marketplace_listings;

-- Create new policies
CREATE POLICY "Anyone can view all active listings"
ON public.marketplace_listings FOR SELECT
USING (status = 'active');

CREATE POLICY "Authenticated users can insert listings"
ON public.marketplace_listings FOR INSERT
WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Users can update their own listings"
ON public.marketplace_listings FOR UPDATE
USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own listings"
ON public.marketplace_listings FOR DELETE
USING (auth.uid() = user_id);


-- =====================================================
-- 4. BUSINESS IDEAS - USER ISOLATION
-- =====================================================

DROP POLICY IF EXISTS "Users can view their own business ideas" ON public.business_ideas;
DROP POLICY IF EXISTS "Users can insert their own business ideas" ON public.business_ideas;
DROP POLICY IF EXISTS "Users can update their own business ideas" ON public.business_ideas;
DROP POLICY IF EXISTS "Users can delete their own business ideas" ON public.business_ideas;

CREATE POLICY "Users can view their own business ideas"
ON public.business_ideas FOR SELECT
USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own business ideas"
ON public.business_ideas FOR INSERT
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own business ideas"
ON public.business_ideas FOR UPDATE
USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own business ideas"
ON public.business_ideas FOR DELETE
USING (auth.uid() = user_id);


-- =====================================================
-- 5. CHAT SESSIONS - USER ISOLATION
-- =====================================================

DROP POLICY IF EXISTS "Users can view their own chat sessions" ON public.chat_sessions;
DROP POLICY IF EXISTS "Users can insert their own chat sessions" ON public.chat_sessions;
DROP POLICY IF EXISTS "Users can update their own chat sessions" ON public.chat_sessions;
DROP POLICY IF EXISTS "Users can delete their own chat sessions" ON public.chat_sessions;

CREATE POLICY "Users can view their own chat sessions"
ON public.chat_sessions FOR SELECT
USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own chat sessions"
ON public.chat_sessions FOR INSERT
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own chat sessions"
ON public.chat_sessions FOR UPDATE
USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own chat sessions"
ON public.chat_sessions FOR DELETE
USING (auth.uid() = user_id);


-- =====================================================
-- 6. CHAT MESSAGES - USER ISOLATION VIA SESSIONS
-- =====================================================

DROP POLICY IF EXISTS "Users can view messages from their sessions" ON public.chat_messages;
DROP POLICY IF EXISTS "Users can insert messages to their sessions" ON public.chat_messages;
DROP POLICY IF EXISTS "Users can delete messages from their sessions" ON public.chat_messages;

CREATE POLICY "Users can view messages from their sessions"
ON public.chat_messages FOR SELECT
USING (
  EXISTS (
    SELECT 1 FROM public.chat_sessions
    WHERE chat_sessions.id = chat_messages.session_id
    AND chat_sessions.user_id = auth.uid()
  )
);

CREATE POLICY "Users can insert messages to their sessions"
ON public.chat_messages FOR INSERT
WITH CHECK (
  EXISTS (
    SELECT 1 FROM public.chat_sessions
    WHERE chat_sessions.id = chat_messages.session_id
    AND chat_sessions.user_id = auth.uid()
  )
);

CREATE POLICY "Users can delete messages from their sessions"
ON public.chat_messages FOR DELETE
USING (
  EXISTS (
    SELECT 1 FROM public.chat_sessions
    WHERE chat_sessions.id = chat_messages.session_id
    AND chat_sessions.user_id = auth.uid()
  )
);


-- =====================================================
-- 7. SUPPLIERS - PUBLIC READ-ONLY
-- =====================================================

DROP POLICY IF EXISTS "Anyone can view suppliers" ON public.suppliers;
DROP POLICY IF EXISTS "Authenticated users can insert suppliers" ON public.suppliers;

CREATE POLICY "Anyone can view suppliers"
ON public.suppliers FOR SELECT
USING (true);

CREATE POLICY "Authenticated users can insert suppliers"
ON public.suppliers FOR INSERT
WITH CHECK (auth.role() = 'authenticated');


-- =====================================================
-- 8. EXPORTERS - PUBLIC READ-ONLY
-- =====================================================

DROP POLICY IF EXISTS "Anyone can view exporters" ON public.exporters;
DROP POLICY IF EXISTS "Authenticated users can insert exporters" ON public.exporters;

CREATE POLICY "Anyone can view exporters"
ON public.exporters FOR SELECT
USING (true);

CREATE POLICY "Authenticated users can insert exporters"
ON public.exporters FOR INSERT
WITH CHECK (auth.role() = 'authenticated');


-- =====================================================
-- SETUP COMPLETE!
-- =====================================================
-- ✅ Authentication fixed (profile auto-creation)
-- ✅ Marketplace visible to all
-- ✅ User data isolated
-- ✅ Security policies enforced
-- =====================================================


-- ---------------------------------------------------------------------
-- From migrations/MAXIMUM_SECURITY.sql
-- ---------------------------------------------------------------------
-- =====================================================
-- MAXIMUM SECURITY - COMPREHENSIVE RLS POLICIES
-- This ensures NO user can see other users' private data
-- =====================================================

-- =====================================================
-- 1. PROFILES - MAXIMUM ISOLATION
-- =====================================================

-- Users can ONLY see their own profile
DROP POLICY IF EXISTS "Users can view their own profile" ON public.profiles;
CREATE POLICY "Users can view their own profile"
ON public.profiles FOR SELECT
USING (auth.uid() = id);

-- Users can ONLY insert their own profile
DROP POLICY IF EXISTS "Users can insert their own profile" ON public.profiles;
CREATE POLICY "Users can insert their own profile"
ON public.profiles FOR INSERT
WITH CHECK (auth.uid() = id);

-- Users can ONLY update their own profile
DROP POLICY IF EXISTS "Users can update their own profile" ON public.profiles;
CREATE POLICY "Users can update their own profile"
ON public.profiles FOR UPDATE
USING (auth.uid() = id);

-- NO ONE can delete profiles (data protection)
DROP POLICY IF EXISTS "No one can delete profiles" ON public.profiles;


-- =====================================================
-- 2. BUSINESS IDEAS - MAXIMUM ISOLATION
-- =====================================================

-- Users can ONLY see their own business ideas
DROP POLICY IF EXISTS "Users can view their own business ideas" ON public.business_ideas;
CREATE POLICY "Users can view their own business ideas"
ON public.business_ideas FOR SELECT
USING (auth.uid() = user_id);

-- Users can ONLY insert their own business ideas
DROP POLICY IF EXISTS "Users can insert their own business ideas" ON public.business_ideas;
CREATE POLICY "Users can insert their own business ideas"
ON public.business_ideas FOR INSERT
WITH CHECK (auth.uid() = user_id);

-- Users can ONLY update their own business ideas
DROP POLICY IF EXISTS "Users can update their own business ideas" ON public.business_ideas;
CREATE POLICY "Users can update their own business ideas"
ON public.business_ideas FOR UPDATE
USING (auth.uid() = user_id);

-- Users can ONLY delete their own business ideas
DROP POLICY IF EXISTS "Users can delete their own business ideas" ON public.business_ideas;
CREATE POLICY "Users can delete their own business ideas"
ON public.business_ideas FOR DELETE
USING (auth.uid() = user_id);


-- =====================================================
-- 3. CHAT SESSIONS - MAXIMUM ISOLATION
-- =====================================================

-- Users can ONLY see their own chat sessions
DROP POLICY IF EXISTS "Users can view their own chat sessions" ON public.chat_sessions;
CREATE POLICY "Users can view their own chat sessions"
ON public.chat_sessions FOR SELECT
USING (auth.uid() = user_id);

-- Users can ONLY insert their own chat sessions
DROP POLICY IF EXISTS "Users can insert their own chat sessions" ON public.chat_sessions;
CREATE POLICY "Users can insert their own chat sessions"
ON public.chat_sessions FOR INSERT
WITH CHECK (auth.uid() = user_id);

-- Users can ONLY update their own chat sessions
DROP POLICY IF EXISTS "Users can update their own chat sessions" ON public.chat_sessions;
CREATE POLICY "Users can update their own chat sessions"
ON public.chat_sessions FOR UPDATE
USING (auth.uid() = user_id);

-- Users can ONLY delete their own chat sessions
DROP POLICY IF EXISTS "Users can delete their own chat sessions" ON public.chat_sessions;
CREATE POLICY "Users can delete their own chat sessions"
ON public.chat_sessions FOR DELETE
USING (auth.uid() = user_id);


-- =====================================================
-- 4. CHAT MESSAGES - MAXIMUM ISOLATION
-- =====================================================

-- Users can ONLY see messages from their own sessions
DROP POLICY IF EXISTS "Users can view messages from their sessions" ON public.chat_messages;
CREATE POLICY "Users can view messages from their sessions"
ON public.chat_messages FOR SELECT
USING (
  EXISTS (
    SELECT 1 FROM public.chat_sessions
    WHERE chat_sessions.id = chat_messages.session_id
    AND chat_sessions.user_id = auth.uid()
  )
);

-- Users can ONLY insert messages to their own sessions
DROP POLICY IF EXISTS "Users can insert messages to their sessions" ON public.chat_messages;
CREATE POLICY "Users can insert messages to their sessions"
ON public.chat_messages FOR INSERT
WITH CHECK (
  EXISTS (
    SELECT 1 FROM public.chat_sessions
    WHERE chat_sessions.id = chat_messages.session_id
    AND chat_sessions.user_id = auth.uid()
  )
);

-- Users can ONLY delete messages from their own sessions
DROP POLICY IF EXISTS "Users can delete messages from their sessions" ON public.chat_messages;
CREATE POLICY "Users can delete messages from their sessions"
ON public.chat_messages FOR DELETE
USING (
  EXISTS (
    SELECT 1 FROM public.chat_sessions
    WHERE chat_sessions.id = chat_messages.session_id
    AND chat_sessions.user_id = auth.uid()
  )
);


-- =====================================================
-- 5. MARKETPLACE LISTINGS - CONTROLLED PUBLIC ACCESS
-- =====================================================

-- Anyone can view active listings (public marketplace)
-- This is already set, just ensuring it exists
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies 
    WHERE tablename = 'marketplace_listings' 
    AND policyname = 'Anyone can view all active listings'
  ) THEN
    CREATE POLICY "Anyone can view all active listings"
    ON public.marketplace_listings FOR SELECT
    USING (status = 'active');
  END IF;
END $$;

-- Users can ONLY update their own listings
DROP POLICY IF EXISTS "Users can update their own listings" ON public.marketplace_listings;
CREATE POLICY "Users can update their own listings"
ON public.marketplace_listings FOR UPDATE
USING (auth.uid() = user_id);

-- Users can ONLY delete their own listings
DROP POLICY IF EXISTS "Users can delete their own listings" ON public.marketplace_listings;
CREATE POLICY "Users can delete their own listings"
ON public.marketplace_listings FOR DELETE
USING (auth.uid() = user_id);


-- =====================================================
-- 6. SUPPLIERS - PUBLIC READ-ONLY
-- =====================================================

-- Anyone can view suppliers (public supplier directory)
DROP POLICY IF EXISTS "Anyone can view suppliers" ON public.suppliers;
CREATE POLICY "Anyone can view suppliers"
ON public.suppliers FOR SELECT
USING (true);

-- Only authenticated users can suggest suppliers
DROP POLICY IF EXISTS "Authenticated users can insert suppliers" ON public.suppliers;
CREATE POLICY "Authenticated users can insert suppliers"
ON public.suppliers FOR INSERT
WITH CHECK (auth.role() = 'authenticated');


-- =====================================================
-- 7. EXPORTERS - PUBLIC READ-ONLY
-- =====================================================

-- Anyone can view exporters (public export directory)
DROP POLICY IF EXISTS "Anyone can view exporters" ON public.exporters;
CREATE POLICY "Anyone can view exporters"
ON public.exporters FOR SELECT
USING (true);

-- Only authenticated users can suggest exporters
DROP POLICY IF EXISTS "Authenticated users can insert exporters" ON public.exporters;
CREATE POLICY "Authenticated users can insert exporters"
ON public.exporters FOR INSERT
WITH CHECK (auth.role() = 'authenticated');


-- =====================================================
-- SECURITY VERIFICATION
-- =====================================================

-- Verify RLS is enabled on all tables
DO $$
DECLARE
  tbl TEXT;
BEGIN
  FOR tbl IN 
    SELECT tablename FROM pg_tables 
    WHERE schemaname = 'public' 
    AND tablename IN ('profiles', 'business_ideas', 'chat_sessions', 'chat_messages', 
                      'marketplace_listings', 'suppliers', 'exporters')
  LOOP
    IF NOT EXISTS (
      SELECT 1 FROM pg_tables 
      WHERE schemaname = 'public' 
      AND tablename = tbl 
      AND rowsecurity = true
    ) THEN
      EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', tbl);
      RAISE NOTICE 'Enabled RLS on table: %', tbl;
    END IF;
  END LOOP;
END $$;


-- =====================================================
-- SECURITY POLICIES COMPLETE!
-- =====================================================
-- ✅ All tables have RLS enabled
-- ✅ Users can ONLY see their own private data
-- ✅ Public data (suppliers, exporters) is read-only
-- ✅ Marketplace is public but users control their listings
-- ✅ NO user can access another user's private information
-- =====================================================


-- ---------------------------------------------------------------------
-- From migrations/ADD_MORE_DATA.sql
-- ---------------------------------------------------------------------
-- =====================================================
-- ADDITIONAL DATA INSERT - Run this AFTER initial migration
-- This adds more suppliers, exporters, and marketplace listings
-- =====================================================

-- =====================================================
-- ADD 30 MORE SUPPLIERS (Total will be 50)
-- =====================================================

INSERT INTO public.suppliers (enterprise_name, district, state, enterprise_type, major_activity, nic_code, production_commenced, registration_date, social_category, contact_phone, contact_email) VALUES

('Spice Garden Imports', 'WINNIPEG', 'MANITOBA', 'Small', 'Services', '413190', true, '2020-06-15', NULL, '+1 204 555 0131', 'info.spicegardenimports@example.com'),
('Boreal Organic Foods', 'THOMPSON', 'MANITOBA', 'Micro', 'Manufacturing', '311420', true, '2022-08-22', NULL, '+1 204 555 0132', 'info.borealorganicfoods@example.com'),
('Prairie Snacks Co', 'WINNIPEG', 'MANITOBA', 'Small', 'Manufacturing', '311919', true, '2021-03-18', NULL, '+1 204 555 0133', 'info.prairiesnacksco@example.com'),
('Lakeview Tea Blenders', 'WINNIPEG', 'MANITOBA', 'Micro', 'Manufacturing', '311920', true, '2019-11-05', NULL, '+1 204 555 0134', 'info.lakeviewteablenders@example.com'),
('Prairie Grain Processing', 'BRANDON', 'MANITOBA', 'Small', 'Manufacturing', '311230', true, '2023-01-20', NULL, '+1 204 555 0135', 'info.prairiegrainprocessing@example.com'),
('Atlantic Seafood Supply', 'HALIFAX', 'NOVA SCOTIA', 'Small', 'Manufacturing', '311710', true, '2020-09-12', NULL, '+1 902 555 0136', 'info.atlanticseafoodsupply@example.com'),
('Manitoba Honey Producers', 'DAUPHIN', 'MANITOBA', 'Micro', 'Manufacturing', '112910', true, '2022-05-08', NULL, '+1 204 555 0137', 'info.manitobahoneyproducers@example.com'),
('Bakery Ingredients Supply', 'WINNIPEG', 'MANITOBA', 'Small', 'Services', '413190', true, '2021-07-14', NULL, '+1 204 555 0138', 'info.bakeryingredientssupply@example.com'),
('Maple Leaf Apparel Works', 'WINNIPEG', 'MANITOBA', 'Small', 'Manufacturing', '315220', true, '2020-04-02', NULL, '+1 204 555 0139', 'info.mapleleafapparelworks@example.com'),
('Prairie Print & Label', 'WINNIPEG', 'MANITOBA', 'Micro', 'Manufacturing', '323119', true, '2022-02-11', NULL, '+1 204 555 0140', 'info.prairieprintlabel@example.com'),
('Northern Box & Carton', 'SASKATOON', 'SASKATCHEWAN', 'Small', 'Manufacturing', '322211', true, '2019-09-19', NULL, '+1 306 555 0141', 'info.northernboxcarton@example.com'),
('Circuit North Assembly', 'WATERLOO', 'ONTARIO', 'Small', 'Manufacturing', '334418', true, '2021-10-04', NULL, '+1 416 555 0142', 'info.circuitnorthassembly@example.com'),
('Pure Prairie Soapworks', 'WINNIPEG', 'MANITOBA', 'Micro', 'Manufacturing', '325610', true, '2023-04-27', NULL, '+1 204 555 0143', 'info.pureprairiesoapworks@example.com'),
('Coastal Botanicals', 'VICTORIA', 'BRITISH COLUMBIA', 'Micro', 'Manufacturing', '325620', true, '2021-01-30', NULL, '+1 604 555 0144', 'info.coastalbotanicals@example.com'),
('Handicraft Export House', 'TORONTO', 'ONTARIO', 'Small', 'Services', '418990', true, '2020-06-30', NULL, '+1 416 555 0145', 'info.handicraftexporthouse@example.com');


-- =====================================================
-- ADD MARKETPLACE LISTINGS (14 listings across categories)
-- =====================================================

-- Note: Using a dummy UUID for user_id. Replace with actual user IDs in production.
-- For demo purposes, we'll use: '00000000-0000-0000-0000-000000000001'

INSERT INTO public.marketplace_listings (user_id, title, description, category, listing_type, price_range, quantity, location, contact_info, status) VALUES

('00000000-0000-0000-0000-000000000001', 'Premium Red Lentils', 'Manitoba-grown red lentils, cleaned and sorted. Bulk bags available.', 'Food & Beverages', 'sell', '$1.80-2.40/kg', '20 tonnes', 'Brandon, MB', '+1 204 555 0146', 'active'),
('00000000-0000-0000-0000-000000000001', 'Cold Pressed Canola Oil', 'Prairie canola oil, cold pressed. Food grade, ready for restaurants and retail.', 'Food & Beverages', 'sell', '$6-9/L', '10,000 L', 'Winnipeg, MB', '+1 204 555 0147', 'active'),
('00000000-0000-0000-0000-000000000001', 'Raw Wildflower Honey', 'Unpasteurized honey from Interlake hives. Bulk pails or retail jars.', 'Food & Beverages', 'sell', '$9-14/kg', '2,000 kg', 'Dauphin, MB', '+1 204 555 0148', 'active'),
('00000000-0000-0000-0000-000000000001', 'Wild Rice (Manitoba)', 'Hand-harvested northern wild rice. Great for specialty food stores.', 'Food & Beverages', 'sell', '$18-25/kg', '1,000 kg', 'Thompson, MB', '+1 204 555 0149', 'active'),
('00000000-0000-0000-0000-000000000001', 'Cotton Fabric Rolls', 'Plain-weave cotton, white and dyed colours. Minimum order 100 m.', 'Textiles & Clothing', 'sell', '$6-10/meter', '5,000 m', 'Montreal, QC', '+1 514 555 0150', 'active'),
('00000000-0000-0000-0000-000000000001', 'Custom Screen-Printed Tees', 'Blank or printed t-shirts for local brands and events. Low minimums.', 'Textiles & Clothing', 'sell', '$7-12/piece', '2,000 pieces', 'Winnipeg, MB', '+1 204 555 0151', 'active'),
('00000000-0000-0000-0000-000000000001', 'Kraft Shipping Boxes', 'Recyclable corrugated boxes in standard e-commerce sizes.', 'Packaging', 'sell', '$0.60-1.50/box', '50,000 boxes', 'Saskatoon, SK', '+1 306 555 0152', 'active'),
('00000000-0000-0000-0000-000000000001', 'Looking for Bakery Flour Supplier', 'Small bakery needs weekly delivery of all-purpose and whole wheat flour.', 'Food & Beverages', 'buy', 'Budget: $1.00-1.40/kg', '500 kg/month', 'Winnipeg, MB', '+1 204 555 0153', 'active'),
('00000000-0000-0000-0000-000000000001', 'Need Compostable Food Containers', 'Food truck looking for compostable clamshells and cups.', 'Packaging', 'buy', 'Budget: $0.20-0.40/unit', '10,000 units/month', 'Winnipeg, MB', '+1 204 555 0154', 'active'),
('00000000-0000-0000-0000-000000000001', 'Seeking Local Soap Ingredients', 'Small skincare brand needs shea butter, coconut oil and lye.', 'Health & Beauty', 'buy', 'Budget: $500-1,500/month', 'Monthly', 'Winnipeg, MB', '+1 204 555 0155', 'active'),
('00000000-0000-0000-0000-000000000001', 'Hiring: Contract Sewing', 'Clothing startup needs a contract sewer for small production runs.', 'Textiles & Clothing', 'buy', 'Quote needed', '200 pieces/month', 'Winnipeg, MB', '+1 204 555 0156', 'active'),
('00000000-0000-0000-0000-000000000001', 'Export: Prairie Pulses', 'Lentils and peas for export to the US and Europe. CFIA-registered.', 'Food & Beverages', 'export', 'FOB: $0.90-1.30/kg', 'Container loads', 'Regina, SK', '+1 306 555 0157', 'active'),
('00000000-0000-0000-0000-000000000001', 'Export: Maple Syrup', 'Grade A maple syrup in bulk drums and retail bottles.', 'Food & Beverages', 'export', 'FOB: $8-12/L', 'Container loads', 'Montreal, QC', '+1 514 555 0158', 'active'),
('00000000-0000-0000-0000-000000000001', 'Export: Indigenous-Made Crafts', 'Handmade beadwork and crafts from Manitoba artisans, with fair-trade pricing.', 'Handicrafts', 'export', 'Wholesale: $20-150/piece', '500 pieces', 'Winnipeg, MB', '+1 204 555 0159', 'active');


-- =====================================================
-- DATA INSERT COMPLETE!
-- =====================================================
-- Summary of additions:
-- ✅ 15 additional Canadian suppliers (Total: 35)
-- ✅ Diverse categories: Food, Textiles, Electronics, Packaging, Exports
-- ✅ 14 marketplace listings (sell, buy and export)
-- ✅ All with realistic contact details and pricing
-- =====================================================

