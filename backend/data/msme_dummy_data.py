"""
Canadian SMB Dummy Supplier Data — Fallback for when Supabase DB and API are unavailable.

This data represents realistic Canadian small and medium businesses in Manitoba and surrounding provinces.
Used exclusively as a Priority 3 fallback.
"""

MSME_DUMMY_DATA = {
    "records": [
        # Food & Beverages Suppliers
        {
            "EnterpriseName": "Prairie Harvest Foods Inc.",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Small",
            "MajorActivity": "Manufacturing",
            "NIC5DigitCode": "10712",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2021-04-10",
            "social_category": "General",
            "contact_phone": "+1 (204) 555-0123",
            "contact_email": "info@prairieharvest.ca"
        },
        {
            "EnterpriseName": "Northern Spice & Herb Co.",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Micro",
            "MajorActivity": "Manufacturing",
            "NIC5DigitCode": "10751",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2020-09-15",
            "social_category": "General",
            "contact_phone": "+1 (204) 555-0456",
            "contact_email": "sales@northernspice.ca"
        },
        {
            "EnterpriseName": "Manitoba Organic Foods Ltd.",
            "District": "BRANDON",
            "State": "MANITOBA",
            "EnterpriseType": "Small",
            "MajorActivity": "Manufacturing",
            "NIC5DigitCode": "10320",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2022-03-20",
            "social_category": "General",
            "contact_phone": "+1 (204) 555-0789",
            "contact_email": "contact@manitobaorganic.ca"
        },
        {
            "EnterpriseName": "Red River Flour Mills",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Medium",
            "MajorActivity": "Manufacturing",
            "NIC5DigitCode": "10611",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2018-06-01",
            "social_category": "General",
            "contact_phone": "+1 (204) 555-1011",
            "contact_email": "info@redriver-flour.ca"
        },
        {
            "EnterpriseName": "Prairies Fresh Dairy Ltd.",
            "District": "STEINBACH",
            "State": "MANITOBA",
            "EnterpriseType": "Small",
            "MajorActivity": "Manufacturing",
            "NIC5DigitCode": "10501",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2020-11-10",
            "social_category": "General",
            "contact_phone": "+1 (204) 555-1213",
            "contact_email": "orders@prairiesfresh.ca"
        },

        # Textile & Clothing Suppliers
        {
            "EnterpriseName": "Manitoba Threads & Textiles",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Small",
            "MajorActivity": "Manufacturing",
            "NIC5DigitCode": "13201",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2019-08-14",
            "social_category": "General",
            "contact_phone": "+1 (204) 555-1415",
            "contact_email": "export@manitobathreads.ca"
        },
        {
            "EnterpriseName": "Western Canada Cotton Co.",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Medium",
            "MajorActivity": "Manufacturing",
            "NIC5DigitCode": "13101",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2017-05-18",
            "social_category": "General",
            "contact_phone": "+1 (204) 555-1617",
            "contact_email": "sales@westerncotton.ca"
        },
        {
            "EnterpriseName": "Northern Style Garments",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Small",
            "MajorActivity": "Manufacturing",
            "NIC5DigitCode": "14101",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2021-10-03",
            "social_category": "General",
            "contact_phone": "+1 (204) 555-1819",
            "contact_email": "info@northernstyle.ca"
        },

        # Electronics & Technology
        {
            "EnterpriseName": "TechNorth Electronics",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Small",
            "MajorActivity": "Manufacturing",
            "NIC5DigitCode": "26401",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2021-07-22",
            "social_category": "General",
            "contact_phone": "+1 (204) 555-2021",
            "contact_email": "contact@technorth.ca"
        },
        {
            "EnterpriseName": "Prairies Smart Components",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Medium",
            "MajorActivity": "Manufacturing",
            "NIC5DigitCode": "26110",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2019-03-30",
            "social_category": "General",
            "contact_phone": "+1 (204) 555-2223",
            "contact_email": "sales@prairiessmart.ca"
        },

        # Agriculture & Raw Materials
        {
            "EnterpriseName": "Green Prairies Agro Suppliers",
            "District": "PORTAGE LA PRAIRIE",
            "State": "MANITOBA",
            "EnterpriseType": "Micro",
            "MajorActivity": "Services",
            "NIC5DigitCode": "01110",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2022-05-12",
            "social_category": "General",
            "contact_phone": "+1 (204) 555-2425",
            "contact_email": "info@greenprairies.ca"
        },
        {
            "EnterpriseName": "Manitoba BioFertilizers Inc.",
            "District": "BRANDON",
            "State": "MANITOBA",
            "EnterpriseType": "Small",
            "MajorActivity": "Manufacturing",
            "NIC5DigitCode": "20121",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2020-10-25",
            "social_category": "General",
            "contact_phone": "+1 (204) 555-2627",
            "contact_email": "sales@manitobabio.ca"
        },

        # Packaging & Industrial
        {
            "EnterpriseName": "EcoPack Canada Solutions",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Small",
            "MajorActivity": "Manufacturing",
            "NIC5DigitCode": "17021",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2022-02-14",
            "social_category": "General",
            "contact_phone": "+1 (204) 555-2829",
            "contact_email": "sales@ecopackcanada.ca"
        },
        {
            "EnterpriseName": "Prairie Chemicals & Polymers",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Medium",
            "MajorActivity": "Manufacturing",
            "NIC5DigitCode": "20111",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2018-12-05",
            "social_category": "General",
            "contact_phone": "+1 (204) 555-3031",
            "contact_email": "orders@prairiechem.ca"
        },

        # Logistics & Export
        {
            "EnterpriseName": "Trans-Canada Logistics Group",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Small",
            "MajorActivity": "Services",
            "NIC5DigitCode": "52291",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2019-09-20",
            "social_category": "General",
            "contact_phone": "+1 (204) 555-3233",
            "contact_email": "export@transcanada-logistics.ca"
        },
        {
            "EnterpriseName": "Quality Assurance Manitoba",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Small",
            "MajorActivity": "Services",
            "NIC5DigitCode": "74909",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2021-06-08",
            "social_category": "General",
            "contact_phone": "+1 (204) 555-3435",
            "contact_email": "info@qamb.ca"
        },

        # Crafts & Artisan
        {
            "EnterpriseName": "Northern Crafts & Artisans",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Micro",
            "MajorActivity": "Manufacturing",
            "NIC5DigitCode": "32120",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2021-04-15",
            "social_category": "General",
            "contact_phone": "+1 (204) 555-3637",
            "contact_email": "sales@northerncrafts.ca"
        },
        {
            "EnterpriseName": "Manitoba Artisan Collective",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Small",
            "MajorActivity": "Manufacturing",
            "NIC5DigitCode": "31091",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2022-08-30",
            "social_category": "General",
            "contact_phone": "+1 (204) 555-3839",
            "contact_email": "info@manitobaartisan.ca"
        },

        # Health & Beauty
        {
            "EnterpriseName": "Prairie Wellness Products",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Small",
            "MajorActivity": "Manufacturing",
            "NIC5DigitCode": "21001",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2020-01-15",
            "social_category": "General",
            "contact_phone": "+1 (204) 555-4041",
            "contact_email": "contact@prairiewellness.ca"
        },
        {
            "EnterpriseName": "Natural Beauty Canada",
            "District": "WINNIPEG",
            "State": "MANITOBA",
            "EnterpriseType": "Micro",
            "MajorActivity": "Manufacturing",
            "NIC5DigitCode": "20423",
            "WhetherProdCommenced": "YES",
            "RegistrationDate": "2023-02-20",
            "social_category": "General",
            "contact_phone": "+1 (204) 555-4243",
            "contact_email": "sales@naturalbeautyca.ca"
        }
    ]
}
