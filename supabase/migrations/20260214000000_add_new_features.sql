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
