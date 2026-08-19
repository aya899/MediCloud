import os 
from supabase import create_client ,Client
from dotenv import load_dotenv 
from datetime import datetime, timedelta
load_dotenv()
# supabase = create_client(
#     os.getenv("SUPABASE_URL"),
#     os.getenv("SUPABASE_SERVICE_KEY")
# )

SUPABASE_URL = os.getenv("SUPABASE_URL")
SUPABASE_KEY = os.getenv("SUPABASE_SERVICE_KEY")
supabase : Client = create_client(SUPABASE_URL,SUPABASE_KEY)
# supabase: Client = create_client(
#     SUPABASE_URL,
#     SUPABASE_KEY,
#     options={
#         "global": {
#             "headers": {
#                 "Authorization": f"Bearer {SUPABASE_KEY}",
#                 "apikey": SUPABASE_KEY
#             }
#         }
#     }
# )

WHO_CONTENT = {
    "articles": [
        {"external_id": "WHO-A001", "title": "Healthy Diet Guidelines", "category": "nutrition", 
         "content_url": "https://www.who.int/news-room/fact-sheets/detail/healthy-diet", "target_audience": "patient"},
        {"external_id": "WHO-A002", "title": "Physical Activity Recommendations", "category": "fitness",
         "content_url": "https://www.who.int/news-room/fact-sheets/detail/physical-activity", "target_audience": "both"},
        {"external_id": "WHO-A003", "title": "Understanding Hypertension", "category": "cardiology",
         "content_url": "https://www.who.int/news-room/fact-sheets/detail/hypertension", "target_audience": "patient"},
        {"external_id": "WHO-A004", "title": "Diabetes Prevention", "category": "endocrinology",
         "content_url": "https://www.who.int/news-room/fact-sheets/detail/diabetes", "target_audience": "patient"},
        {"external_id": "WHO-A005", "title": "Cardiovascular Disease Overview", "category": "cardiology",
         "content_url": "https://www.who.int/news-room/fact-sheets/detail/cardiovascular-diseases-(cvds)", "target_audience": "both"},
    ],
    "guidelines": [
        {"external_id": "WHO-G001", "title": "HEARTS Technical Package", "category": "cardiology",
         "content_url": "https://www.who.int/publications/i/item/hearts-technical-package", "version": "2.0"},
        {"external_id": "WHO-G002", "title": "Hypertension Management Guidelines", "category": "cardiology",
         "content_url": "https://www.who.int/publications/i/item/9789240081062", "version": "2024"},
        {"external_id": "WHO-G003", "title": "WHO PEN - Essential NCD Interventions", "category": "general",
         "content_url": "https://www.who.int/publications/i/item/9789240009226", "version": "2.0"},
        {"external_id": "WHO-G004", "title": "Diabetes Management Protocol", "category": "endocrinology",
         "content_url": "https://www.who.int/publications/i/item/who-ucn-ncd-20.1", "version": "1.5"},
    ]
}

MOH_CONTENT = {
    "articles": [
        {"external_id": "MOH-A001", "title": "Understanding Blood Pressure", "category": "cardiology",
         "content_url": "https://www.cdc.gov/bloodpressure/about.htm", "target_audience": "patient"},
        {"external_id": "MOH-A002", "title": "Heart Disease Prevention", "category": "cardiology",
         "content_url": "https://www.cdc.gov/heartdisease/prevention.htm", "target_audience": "patient"},
        {"external_id": "MOH-A003", "title": "Living with Diabetes", "category": "endocrinology",
         "content_url": "https://www.cdc.gov/diabetes/managing/index.html", "target_audience": "patient"},
        {"external_id": "MOH-A004", "title": "Stroke Warning Signs", "category": "neurology",
         "content_url": "https://www.cdc.gov/stroke/signs_symptoms.htm", "target_audience": "both"},
    ],
    "guidelines": [
        {"external_id": "MOH-G001", "title": "Hypertension Treatment Protocol", "category": "cardiology",
         "content_url": "https://www.aafp.org/pubs/afp/issues/2014/1001/p503.html", "version": "8.0"},
        {"external_id": "MOH-G002", "title": "Diabetes Standards of Care 2024", "category": "endocrinology",
         "content_url": "https://diabetesjournals.org/care/issue/47/Supplement_1", "version": "2024"},
        {"external_id": "MOH-G003", "title": "Heart Failure Guidelines", "category": "cardiology",
         "content_url": "https://www.acc.org/Guidelines/Hubs/Heart-Failure", "version": "2023"},
    ]
}

SYNDICATE_CONTENT = {
    "articles": [
        {"external_id": "SYN-A001", "title": "Medical Ethics Fundamentals", "category": "ethics",
         "content_url": "https://www.ama-assn.org/delivering-care/ethics/code-medical-ethics-overview", "target_audience": "doctor"},
        {"external_id": "SYN-A002", "title": "Physician Wellness", "category": "wellness",
         "content_url": "https://www.ama-assn.org/practice-management/physician-health/physician-burnout", "target_audience": "doctor"},
    ],
    "guidelines": [
        {"external_id": "SYN-G001", "title": "Code of Medical Ethics", "category": "ethics",
         "content_url": "https://www.ama-assn.org/delivering-care/ethics/code-medical-ethics-overview", "version": "2024"},
        {"external_id": "SYN-G002", "title": "Informed Consent Standards", "category": "ethics",
         "content_url": "https://www.ama-assn.org/delivering-care/ethics/informed-consent", "version": "2.0"},
        {"external_id": "SYN-G003", "title": "Telemedicine Guidelines", "category": "telehealth",
         "content_url": "https://www.ama-assn.org/practice-management/digital/ama-telehealth-policy", "version": "2.0"},
        {"external_id": "SYN-G004", "title": "Patient Confidentiality", "category": "ethics",
         "content_url": "https://www.ama-assn.org/delivering-care/ethics/patient-physician-relationships", "version": "1.0"},
    ]
}

GOVERNMENT_PROVIDER = {
    "name": "General Authority for Health Insurance",
    "provider_code": "GAHI",
    "contact_email": "info@healthinsurance.gov.eg",
    "contact_phone": "+20-2-12345678"
}

INSURANCE_BENEFITS = [
    {"benefit_name": "General Consultation", "category": "consultation", "coverage": 80, "max_amount": 500, "annual_limit": 5000},
    {"benefit_name": "Specialist Consultation", "category": "consultation", "coverage": 70, "max_amount": 1000, "annual_limit": 10000},
    {"benefit_name": "Blood Tests", "category": "laboratory", "coverage": 90, "max_amount": 300, "annual_limit": 3000},
    {"benefit_name": "X-Ray & Imaging", "category": "radiology", "coverage": 85, "max_amount": 2000, "annual_limit": 10000},
    {"benefit_name": "MRI & CT Scan", "category": "radiology", "coverage": 75, "max_amount": 5000, "annual_limit": 15000, "preauth": True},
    {"benefit_name": "Emergency Room", "category": "emergency", "coverage": 100, "max_amount": 10000, "annual_limit": 50000},
    {"benefit_name": "Minor Surgery", "category": "surgery", "coverage": 80, "max_amount": 15000, "annual_limit": 30000, "preauth": True},
    {"benefit_name": "Major Surgery", "category": "surgery", "coverage": 70, "max_amount": 50000, "annual_limit": 100000, "preauth": True},
    {"benefit_name": "Prescription Medication", "category": "medication", "coverage": 75, "max_amount": 200, "annual_limit": 5000},
    {"benefit_name": "Annual Checkup", "category": "preventive", "coverage": 100, "max_amount": 1000, "annual_limit": 1000},
    {"benefit_name": "Vaccination", "category": "preventive", "coverage": 100, "max_amount": 500, "annual_limit": 2000},
    {"benefit_name": "Dental Cleaning", "category": "dental", "coverage": 80, "max_amount": 300, "annual_limit": 2000},
    {"benefit_name": "Eye Examination", "category": "optical", "coverage": 80, "max_amount": 200, "annual_limit": 1000},
    {"benefit_name": "Maternity Care", "category": "maternity", "coverage": 90, "max_amount": 20000, "annual_limit": 30000},
]

CARE_PLAN = [
    {"name": "Annual Health Checkup", "type": "checkup", "instructions": "Fasting required for 12 hours before appointment"},
    {"name": "Diabetes Screening", "type": "screening", "instructions": "Fasting blood glucose test required"},
    {"name": "Cardiac Risk Assessment", "type": "screening", "instructions": "Includes ECG and lipid profile"},
    {"name": "Flu Vaccination", "type": "vaccination", "instructions": "Annual flu shot"},
    {"name": "Blood Pressure Follow-up", "type": "followup", "instructions": "Bring your BP log from the last month"},
    {"name": "Lab Work - Complete Blood Count", "type": "lab_test", "instructions": "No special preparation needed"},
]

def sync_who():
    for article in WHO_CONTENT["articles"]:
        result=supabase.rpc('simulate_who_api_sync',{
            'p_content_type':'article',
            'p_external_id':article['external_id'],
            'p_title':article['title'],
            'p_category':article['category'],
            'p_content_url':article['content_url'],
            'p_target_audience':article['target_audience']
        }).execute()

    for guideline in WHO_CONTENT["guidelines"]:
        result = supabase.rpc('simulate_who_api_sync', {
            'p_content_type': 'guideline',
            'p_external_id': guideline['external_id'],
            'p_title': guideline['title'],
            'p_category': guideline['category'],
            'p_content_url': guideline['content_url'],
            'p_version': guideline['version']
        }).execute()
    print('done1')

def sync_syndicate():
    
    for article in SYNDICATE_CONTENT["articles"]:
        result = supabase.rpc('simulate_syndicate_api_sync', {
            'p_content_type': 'article',
            'p_external_id': article['external_id'],
            'p_title': article['title'],
            'p_category': article['category'],
            'p_content_url': article['content_url'],
            'p_target_audience': article['target_audience']
        }).execute()
        
    
    for guideline in SYNDICATE_CONTENT["guidelines"]:
        result = supabase.rpc('simulate_syndicate_api_sync', {
            'p_content_type': 'guideline',
            'p_external_id': guideline['external_id'],
            'p_title': guideline['title'],
            'p_category': guideline['category'],
            'p_content_url': guideline['content_url'],
            'p_version': guideline['version']
        }).execute()

    print("done2")

def sync_moh(): 
    for article in MOH_CONTENT["articles"]:
        result = supabase.rpc('simulate_moh_api_sync', {
            'p_content_type': 'article',
            'p_external_id': article['external_id'],
            'p_title': article['title'],
            'p_category': article['category'],
            'p_content_url': article['content_url'],
            'p_target_audience': article['target_audience']
        }).execute()
    
    for guideline in MOH_CONTENT["guidelines"]:
        result = supabase.rpc('simulate_moh_api_sync', {
            'p_content_type': 'guideline',
            'p_external_id': guideline['external_id'],
            'p_title': guideline['title'],
            'p_category': guideline['category'],
            'p_content_url': guideline['content_url'],
            'p_version': guideline['version']
        }).execute()

    print("done3")


def sync_insurance_provider():

    result = supabase.table("insurance_providers").select("id").eq(
        "provider_code", GOVERNMENT_PROVIDER["provider_code"]
    ).execute()
    
    if result.data:
        provider_id = result.data[0]["id"]
        print(f"Provider exists: {GOVERNMENT_PROVIDER['name']}")
        print(f"ID: {provider_id}")
        return provider_id
    else:
        result = supabase.table("insurance_providers").insert(GOVERNMENT_PROVIDER).execute()
        provider_id = result.data[0]["id"]
        print(f"Created: {GOVERNMENT_PROVIDER['name']}")
        print(f"ID: {provider_id}")
        return provider_id


def sync_insurance_benefits(provider_id: int):
    for idx, benefit in enumerate(INSURANCE_BENEFITS, 1):
        external_id = f"GAHI-BEN-{benefit['category'].upper()[:3]}-{idx:03d}"

        existing = supabase.table("insurance_benefits").select("benefit_id").eq(
            "external_id", external_id
        ).execute()
        
        data = {
            "provider_id": provider_id,
            "benefit_name": benefit["benefit_name"],
            "benefit_category": benefit["category"],
            "coverage_percentage": benefit["coverage"],
            "max_coverage_amount": benefit["max_amount"],
            "annual_limit": benefit["annual_limit"],
            "requires_preauthorization": benefit.get("preauth", False),
            "external_id": external_id,
            "created_at": datetime.now().isoformat()
        }
        
        if existing.data:
            supabase.table("insurance_benefits").update(data).eq(
                "external_id", external_id
            ).execute()
            print(f"Updated: {benefit['benefit_name']}")
        else:
            supabase.table("insurance_benefits").insert(data).execute()
            print(f"Created: {benefit['benefit_name']}")
        
        print(f"Coverage: {benefit['coverage']}% | Limit: {benefit['annual_limit']} EGP")

def create_test_patient_coverage(provider_id: int):
    patients = supabase.table("patients").select("id").limit(5).execute()
    
    for i, patient in enumerate(patients.data):
        existing = supabase.table("patient_insurance_coverage").select("coverage_id").eq(
            "patient_id", patient["id"]
        ).execute()
        
        if not existing.data:
            data = {
                "patient_id": patient["id"],
                "provider_id": provider_id,
                "insurance_number": f"INS-2024-{i+1:03d}",
                "plan_type": "standard",
                "subscriber_type": "primary",
                "employment_category": "government_employee",
                "coverage_start_date": "2024-01-01",
                "is_active": True,
                "is_verified": True
            }
            supabase.table("patient_insurance_coverage").insert(data).execute()
            print(f"Created coverage for patient: {patient['id']}")

if __name__ == "__main__":
    print("HEALTH CONTENT API SIMULATOR")
    
    # sync_who()
    # sync_moh()
    # sync_syndicate()
    provider_id = sync_insurance_provider()
    # sync_insurance_benefits(provider_id)
    create_test_patient_coverage(provider_id)
    print("ALL CONTENT SYNCED!")