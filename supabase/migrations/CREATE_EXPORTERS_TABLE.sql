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
