-- =====================================================
-- RESEED_CANADA.sql
-- Run this ONCE in the Supabase SQL Editor if your database still has the
-- old India sample data. It removes only the old sample rows and adds the
-- Canadian sample data. Your own users, plans and listings are not touched.
-- Safe to run more than once.
-- =====================================================

DO $$
BEGIN
  -- 1. Suppliers (linked supplier_materials rows are removed by ON DELETE CASCADE)
  IF to_regclass('public.suppliers') IS NOT NULL THEN
    DELETE FROM public.suppliers WHERE contact_phone LIKE '+91%';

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
('Natural Beauty Cosmetics', 'WINNIPEG', 'MANITOBA', 'Micro', 'Manufacturing', '325620', true, '2023-03-15'::date, NULL, '+1 204 555 0120', 'info.naturalbeautycosmetics@example.com'),
('Spice Garden Imports', 'WINNIPEG', 'MANITOBA', 'Small', 'Services', '413190', true, '2020-06-15'::date, NULL, '+1 204 555 0131', 'info.spicegardenimports@example.com'),
('Boreal Organic Foods', 'THOMPSON', 'MANITOBA', 'Micro', 'Manufacturing', '311420', true, '2022-08-22'::date, NULL, '+1 204 555 0132', 'info.borealorganicfoods@example.com'),
('Prairie Snacks Co', 'WINNIPEG', 'MANITOBA', 'Small', 'Manufacturing', '311919', true, '2021-03-18'::date, NULL, '+1 204 555 0133', 'info.prairiesnacksco@example.com'),
('Lakeview Tea Blenders', 'WINNIPEG', 'MANITOBA', 'Micro', 'Manufacturing', '311920', true, '2019-11-05'::date, NULL, '+1 204 555 0134', 'info.lakeviewteablenders@example.com'),
('Prairie Grain Processing', 'BRANDON', 'MANITOBA', 'Small', 'Manufacturing', '311230', true, '2023-01-20'::date, NULL, '+1 204 555 0135', 'info.prairiegrainprocessing@example.com'),
('Atlantic Seafood Supply', 'HALIFAX', 'NOVA SCOTIA', 'Small', 'Manufacturing', '311710', true, '2020-09-12'::date, NULL, '+1 902 555 0136', 'info.atlanticseafoodsupply@example.com'),
('Manitoba Honey Producers', 'DAUPHIN', 'MANITOBA', 'Micro', 'Manufacturing', '112910', true, '2022-05-08'::date, NULL, '+1 204 555 0137', 'info.manitobahoneyproducers@example.com'),
('Bakery Ingredients Supply', 'WINNIPEG', 'MANITOBA', 'Small', 'Services', '413190', true, '2021-07-14'::date, NULL, '+1 204 555 0138', 'info.bakeryingredientssupply@example.com'),
('Maple Leaf Apparel Works', 'WINNIPEG', 'MANITOBA', 'Small', 'Manufacturing', '315220', true, '2020-04-02'::date, NULL, '+1 204 555 0139', 'info.mapleleafapparelworks@example.com'),
('Prairie Print & Label', 'WINNIPEG', 'MANITOBA', 'Micro', 'Manufacturing', '323119', true, '2022-02-11'::date, NULL, '+1 204 555 0140', 'info.prairieprintlabel@example.com'),
('Northern Box & Carton', 'SASKATOON', 'SASKATCHEWAN', 'Small', 'Manufacturing', '322211', true, '2019-09-19'::date, NULL, '+1 306 555 0141', 'info.northernboxcarton@example.com'),
('Circuit North Assembly', 'WATERLOO', 'ONTARIO', 'Small', 'Manufacturing', '334418', true, '2021-10-04'::date, NULL, '+1 416 555 0142', 'info.circuitnorthassembly@example.com'),
('Pure Prairie Soapworks', 'WINNIPEG', 'MANITOBA', 'Micro', 'Manufacturing', '325610', true, '2023-04-27'::date, NULL, '+1 204 555 0143', 'info.pureprairiesoapworks@example.com'),
('Coastal Botanicals', 'VICTORIA', 'BRITISH COLUMBIA', 'Micro', 'Manufacturing', '325620', true, '2021-01-30'::date, NULL, '+1 604 555 0144', 'info.coastalbotanicals@example.com'),
('Handicraft Export House', 'TORONTO', 'ONTARIO', 'Small', 'Services', '418990', true, '2020-06-30'::date, NULL, '+1 416 555 0145', 'info.handicraftexporthouse@example.com')
    ) AS v(enterprise_name, district, state, enterprise_type, major_activity, nic_code, production_commenced, registration_date, social_category, contact_phone, contact_email)
    WHERE NOT EXISTS (SELECT 1 FROM public.suppliers s WHERE s.enterprise_name = v.enterprise_name);
  END IF;

  -- 2. Demo marketplace listings (only the built-in demo user)
  IF to_regclass('public.marketplace_listings') IS NOT NULL THEN
    DELETE FROM public.marketplace_listings
    WHERE user_id = '00000000-0000-0000-0000-000000000001' AND contact_info LIKE '+91%';

    IF NOT EXISTS (SELECT 1 FROM public.marketplace_listings
                   WHERE user_id = '00000000-0000-0000-0000-000000000001' AND location LIKE '%, MB') THEN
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
    END IF;
  END IF;

  -- 3. Exporters
  IF to_regclass('public.exporters') IS NOT NULL THEN
    DELETE FROM public.exporters WHERE contact_phone LIKE '+91%';

    IF NOT EXISTS (SELECT 1 FROM public.exporters WHERE contact_phone LIKE '+1 %') THEN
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
    END IF;
  END IF;

  -- 4. Market research links
  IF to_regclass('public.market_research_links') IS NOT NULL THEN
    DELETE FROM public.market_research_links WHERE location = 'India';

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
    WHERE NOT EXISTS (SELECT 1 FROM public.market_research_links m WHERE m.title = v.title);
  END IF;

  -- 5. Export resources
  IF to_regclass('public.export_resources') IS NOT NULL THEN
    DELETE FROM public.export_resources WHERE title NOT IN ('CRA Business Number + Import-Export (RM) Account', 'GST/HST Registration', 'CBSA Export Reporting (CERS)', 'Trade Commissioner Service', 'EDC - Export Development Canada', 'Canadian Manufacturers & Exporters', 'Canadian Agri-Food Trade Alliance', 'CanExport SMEs', 'CUSMA / Free Trade Agreements', 'Export Documentation Checklist', 'Letter of Credit (LC) Guide', 'Trade Data Online', 'Canadian Company Capabilities');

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
    WHERE NOT EXISTS (SELECT 1 FROM public.export_resources e WHERE e.title = v.title);
  END IF;

  -- 6. Raw material prices in CAD
  IF to_regclass('public.raw_materials') IS NOT NULL THEN
    UPDATE public.raw_materials SET name = 'All-Purpose Flour'
    WHERE name = 'Wheat Flour (Maida)'
      AND NOT EXISTS (SELECT 1 FROM public.raw_materials WHERE name = 'All-Purpose Flour');
    UPDATE public.raw_materials r SET avg_cost_per_unit = v.price
    FROM (VALUES ('All-Purpose Flour', 1.20), ('Sugar', 1.50), ('Butter', 11.00), ('Yeast', 14.00),
                 ('Cotton Fabric', 8.00), ('Sewing Thread', 3.00), ('Buttons', 4.00)) AS v(name, price)
    WHERE r.name = v.name;
  END IF;
  -- 7. Link sample suppliers to raw materials again
  IF to_regclass('public.supplier_materials') IS NOT NULL AND to_regclass('public.raw_materials') IS NOT NULL THEN
    INSERT INTO public.supplier_materials (supplier_id, material_id)
    SELECT s.id, m.id FROM public.suppliers s JOIN public.raw_materials m
      ON (s.enterprise_name = 'Prairie Harvest Foods' AND m.name IN ('All-Purpose Flour', 'Sugar'))
      OR (s.enterprise_name = 'Cotton Craft Textiles' AND m.name = 'Cotton Fabric')
    ON CONFLICT DO NOTHING;
  END IF;
END $$;

SELECT 'Canadian sample data ready ✅' AS status;
