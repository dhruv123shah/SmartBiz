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
