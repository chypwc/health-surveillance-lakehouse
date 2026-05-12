from datetime import date
from pathlib import Path
import random 

# Reproducible seed
RANDOM_SEED = 52568
random.seed(RANDOM_SEED)

# Export batch dates: folders and batch_date values.
EXPORT_DATES = [
    date(2026, 5, 1),
    date(2026, 5, 2),
    date(2026, 5, 3),
    date(2026, 5, 4),
    date(2026, 5, 5),
    date(2026, 5, 6),
    date(2026, 5, 7),
    date(2026, 5, 8),
    date(2026, 5, 9),
    date(2026, 5, 10),
]


# Event dates: notification_date, onset_date, test_date, etc.
EVENT_START_DATE = date(2025, 1, 1)
EVENT_END_DATE = date(2026, 5, 10)

# Planned row counts per full daily snapshot.
ROW_COUNT_PLAN = {
    date(2026, 5, 1): {"cases": 18500, "tests": 37000},
    date(2026, 5, 2): {"cases": 18700, "tests": 37350},
    date(2026, 5, 3): {"cases": 18900, "tests": 37700},
    date(2026, 5, 4): {"cases": 19100, "tests": 38050},
    date(2026, 5, 5): {"cases": 19250, "tests": 38400},
    date(2026, 5, 6): {"cases": 19400, "tests": 38750},
    date(2026, 5, 7): {"cases": 19550, "tests": 39100},
    date(2026, 5, 8): {"cases": 19700, "tests": 39400},
    date(2026, 5, 9): {"cases": 19850, "tests": 39700},
    date(2026, 5, 10): {"cases": 20000, "tests": 40000},
}



# Latest snapshot totals.
N_PATIENTS = 5000
N_CASES = ROW_COUNT_PLAN[date(2026, 5, 10)]["cases"]
N_TESTS = ROW_COUNT_PLAN[date(2026, 5, 10)]["tests"]
N_FACILITIES = 30

# Raw output root. Daily folders will be created under this path.
RAW_OUTPUT_ROOT = Path("data/raw")


# Patient-related controlled values.
AGE_GROUPS = [
    "0-4",
    "5-11",
    "12-17",
    "18-29",
    "30-49",
    "50-69",
    "70+",
]

SEX_VALUES = [
    "Female",
    "Male",
    "Intersex",
    "Not stated",
]

GENDER_VALUES = [
    "Woman",
    "Man",
    "Non-binary",
    "Different term",
    "Prefer not to answer",
    "Not stated",
]

SUBURBS_POSTCODES =  [
    {"region": "Belconnen", "suburb": "Belconnen", "postcode": "2617"},
    {"region": "Belconnen", "suburb": "Bruce", "postcode": "2617"},
    {"region": "Belconnen", "suburb": "Charnwood", "postcode": "2615"},
    {"region": "Belconnen", "suburb": "Holt", "postcode": "2615"},
    {"region": "Belconnen", "suburb": "Macquarie", "postcode": "2614"},
    {"region": "Gungahlin", "suburb": "Gungahlin", "postcode": "2912"},
    {"region": "Gungahlin", "suburb": "Amaroo", "postcode": "2914"},
    {"region": "Gungahlin", "suburb": "Casey", "postcode": "2913"},
    {"region": "North Canberra", "suburb": "Dickson", "postcode": "2602"},
    {"region": "North Canberra", "suburb": "Ainslie", "postcode": "2602"},
    {"region": "South Canberra", "suburb": "Kingston", "postcode": "2604"},
    {"region": "South Canberra", "suburb": "Narrabundah", "postcode": "2604"},
    {"region": "South Canberra", "suburb": "Red Hill", "postcode": "2603"},
    {"region": "Woden Valley", "suburb": "Phillip", "postcode": "2606"},
    {"region": "Woden Valley", "suburb": "Woden", "postcode": "2606"},
    {"region": "Woden Valley", "suburb": "Garran", "postcode": "2605"},
    {"region": "Tuggeranong", "suburb": "Tuggeranong", "postcode": "2900"},
    {"region": "Tuggeranong", "suburb": "Greenway", "postcode": "2900"},
    {"region": "Tuggeranong", "suburb": "Kambah", "postcode": "2902"},
    {"region": "Weston Creek", "suburb": "Weston Creek", "postcode": "2611"},
]


INDIGENOUS_STATUS_VALUES = [
    "Aboriginal",
    "Torres Strait Islander",
    "Aboriginal and Torres Strait Islander",
    "Neither Aboriginal nor Torres Strait Islander",
    "Not stated",
]

COUNTRIES_OF_BIRTH = [
    "Australia",
    "New Zealand",
    "England",
    "India",
    "China",
    "Philippines",
    "Vietnam",
    "Nepal",
    "Other",
    "Not stated",
]

PREFERRED_LANGUAGES = [
    "English",
    "Mandarin",
    "Hindi",
    "Vietnamese",
    "Arabic",
    "Nepali",
    "Spanish",
    "Other",
    "Not stated",
]


# Case-related controlled values.
DISEASE_TYPES = [
    "COVID-like respiratory illness",
    "Influenza-like illness",
    "RSV-like illness",
    "Other acute respiratory illness",
]

CASE_STATUSES = [
    "New",
    "Under investigation",
    "Confirmed",
    "Recovered",
    "Closed",
]

EXPOSURE_SETTINGS = [
    "Household",
    "Residential care",
    "Healthcare facility",
    "School or childcare",
    "Workplace",
    "Community",
    "Unknown",
]


# Test-related controlled values.
SPECIMEN_TYPES = [
    "Nasopharyngeal swab",
    "Throat swab",
    "Saliva",
    "Sputum",
    "Unknown",
]

TEST_TYPES = [
    "PCR",
    "RAT",
    "Culture",
    "Serology",
]

TEST_RESULTS = [
    "Positive",
    "Negative",
    "Inconclusive",
    "Pending",
]

LAB_NAMES = [
    "ACT Pathology",
    "National Reference Lab",
    "Private Pathology Partner",
]


# Facility-related controlled values.
FACILITY_TYPES = [
    "Hospital",
    "Walk-in Centre",
    "General Practice",
    "Residential Care",
    "Community Health Centre",
    "Pathology Collection Centre",
]

HOSPITAL_LOCATIONS = [
    {"region": "Woden Valley", "suburb": "Garran", "postcode": "2605"},
    {"region": "Belconnen", "suburb": "Bruce", "postcode": "2617"},
]

NON_HOSPITAL_FACILITY_TYPES = [
    "Walk-in Centre",
    "General Practice",
    "Residential Care",
    "Community Health Centre",
    "Pathology Collection Centre",
]


REGIONS = [
    "North Canberra",
    "South Canberra",
    "Belconnen",
    "Gungahlin",
    "Tuggeranong",
    "Woden Valley",
    "Weston Creek",
]