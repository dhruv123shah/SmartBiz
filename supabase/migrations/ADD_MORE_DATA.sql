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
