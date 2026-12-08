"""
Sample Canadian supplier data, used when the Supabase database is not available.

This data represents realistic Canadian small and medium businesses in Manitoba and surrounding provinces.
All companies and contact details are fictional sample data.
"""

SAMPLE_SUPPLIER_DATA = {
    "records": [
        # Food & Beverages Suppliers
        {
            "EnterpriseName": "Prairie Harvest Foods Inc.",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Small",
            "MajorActivity": "Manufacturing",
            "IndustryCode": "311811",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2021-04-10",
            "contact_phone": "+1 (204) 555-0123",
            "contact_email": "info.prairieharvest@example.com"
        },
        {
            "EnterpriseName": "Northern Spice & Herb Co.",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Micro",
            "MajorActivity": "Manufacturing",
            "IndustryCode": "311940",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2020-09-15",
            "contact_phone": "+1 (204) 555-0456",
            "contact_email": "sales.northernspice@example.com"
        },
        {
            "EnterpriseName": "Manitoba Organic Foods Ltd.",
            "District": "BRANDON",
            "State": "MANITOBA",
            "EnterpriseType": "Small",
            "MajorActivity": "Manufacturing",
            "IndustryCode": "311420",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2022-03-20",
            "contact_phone": "+1 (204) 555-0789",
            "contact_email": "contact.manitobaorganic@example.com"
        },
        {
            "EnterpriseName": "Red River Flour Mills",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Medium",
            "MajorActivity": "Manufacturing",
            "IndustryCode": "311211",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2018-06-01",
            "contact_phone": "+1 (204) 555-1011",
            "contact_email": "info.redriver-flour@example.com"
        },
        {
            "EnterpriseName": "Prairies Fresh Dairy Ltd.",
            "District": "STEINBACH",
            "State": "MANITOBA",
            "EnterpriseType": "Small",
            "MajorActivity": "Manufacturing",
            "IndustryCode": "311511",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2020-11-10",
            "contact_phone": "+1 (204) 555-1213",
            "contact_email": "orders.prairiesfresh@example.com"
        },

        # Textile & Clothing Suppliers
        {
            "EnterpriseName": "Manitoba Threads & Textiles",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Small",
            "MajorActivity": "Manufacturing",
            "IndustryCode": "313210",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2019-08-14",
            "contact_phone": "+1 (204) 555-1415",
            "contact_email": "export.manitobathreads@example.com"
        },
        {
            "EnterpriseName": "Western Canada Cotton Co.",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Medium",
            "MajorActivity": "Manufacturing",
            "IndustryCode": "313110",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2017-05-18",
            "contact_phone": "+1 (204) 555-1617",
            "contact_email": "sales.westerncotton@example.com"
        },
        {
            "EnterpriseName": "Northern Style Garments",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Small",
            "MajorActivity": "Manufacturing",
            "IndustryCode": "315250",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2021-10-03",
            "contact_phone": "+1 (204) 555-1819",
            "contact_email": "info.northernstyle@example.com"
        },

        # Electronics & Technology
        {
            "EnterpriseName": "TechNorth Electronics",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Small",
            "MajorActivity": "Manufacturing",
            "IndustryCode": "334310",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2021-07-22",
            "contact_phone": "+1 (204) 555-2021",
            "contact_email": "contact.technorth@example.com"
        },
        {
            "EnterpriseName": "Prairies Smart Components",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Medium",
            "MajorActivity": "Manufacturing",
            "IndustryCode": "334413",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2019-03-30",
            "contact_phone": "+1 (204) 555-2223",
            "contact_email": "sales.prairiessmart@example.com"
        },

        # Agriculture & Raw Materials
        {
            "EnterpriseName": "Green Prairies Agro Suppliers",
            "District": "PORTAGE LA PRAIRIE",
            "State": "MANITOBA",
            "EnterpriseType": "Micro",
            "MajorActivity": "Services",
            "IndustryCode": "111140",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2022-05-12",
            "contact_phone": "+1 (204) 555-2425",
            "contact_email": "info.greenprairies@example.com"
        },
        {
            "EnterpriseName": "Manitoba BioFertilizers Inc.",
            "District": "BRANDON",
            "State": "MANITOBA",
            "EnterpriseType": "Small",
            "MajorActivity": "Manufacturing",
            "IndustryCode": "325314",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2020-10-25",
            "contact_phone": "+1 (204) 555-2627",
            "contact_email": "sales.manitobabio@example.com"
        },

        # Packaging & Industrial
        {
            "EnterpriseName": "EcoPack Canada Solutions",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Small",
            "MajorActivity": "Manufacturing",
            "IndustryCode": "322211",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2022-02-14",
            "contact_phone": "+1 (204) 555-2829",
            "contact_email": "sales.ecopackcanada@example.com"
        },
        {
            "EnterpriseName": "Prairie Chemicals & Polymers",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Medium",
            "MajorActivity": "Manufacturing",
            "IndustryCode": "325199",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2018-12-05",
            "contact_phone": "+1 (204) 555-3031",
            "contact_email": "orders.prairiechem@example.com"
        },

        # Logistics & Export
        {
            "EnterpriseName": "Trans-Canada Logistics Group",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Small",
            "MajorActivity": "Services",
            "IndustryCode": "488510",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2019-09-20",
            "contact_phone": "+1 (204) 555-3233",
            "contact_email": "export.transcanada-logistics@example.com"
        },
        {
            "EnterpriseName": "Quality Assurance Manitoba",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Small",
            "MajorActivity": "Services",
            "IndustryCode": "541990",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2021-06-08",
            "contact_phone": "+1 (204) 555-3435",
            "contact_email": "info.qamb@example.com"
        },

        # Crafts & Artisan
        {
            "EnterpriseName": "Northern Crafts & Artisans",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Micro",
            "MajorActivity": "Manufacturing",
            "IndustryCode": "339910",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2021-04-15",
            "contact_phone": "+1 (204) 555-3637",
            "contact_email": "sales.northerncrafts@example.com"
        },
        {
            "EnterpriseName": "Manitoba Artisan Collective",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Small",
            "MajorActivity": "Manufacturing",
            "IndustryCode": "337121",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2022-08-30",
            "contact_phone": "+1 (204) 555-3839",
            "contact_email": "info.manitobaartisan@example.com"
        },

        # Health & Beauty
        {
            "EnterpriseName": "Prairie Wellness Products",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Small",
            "MajorActivity": "Manufacturing",
            "IndustryCode": "325410",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2020-01-15",
            "contact_phone": "+1 (204) 555-4041",
            "contact_email": "contact.prairiewellness@example.com"
        },
        {
            "EnterpriseName": "Natural Beauty Canada",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Micro",
            "MajorActivity": "Manufacturing",
            "IndustryCode": "325620",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2023-02-20",
            "contact_phone": "+1 (204) 555-4243",
            "contact_email": "sales.naturalbeautyca@example.com"
        }
    ]
}
