import random 
from datetime import date, timedelta

from config import (
    HOSPITAL_LOCATIONS, NON_HOSPITAL_FACILITY_TYPES,
    N_FACILITIES, SUBURBS_POSTCODES,
    AGE_GROUPS, COUNTRIES_OF_BIRTH, INDIGENOUS_STATUS_VALUES,
    N_PATIENTS, PREFERRED_LANGUAGES, SEX_VALUES,
    CASE_STATUSES, DISEASE_TYPES, EVENT_END_DATE, EXPORT_DATES,
    EVENT_START_DATE, EXPOSURE_SETTINGS, 
    ROW_COUNT_PLAN, 
    LAB_NAMES, N_TESTS, SPECIMEN_TYPES, TEST_RESULTS, TEST_TYPES
)
from helpers import weighted_choice, random_date



# Facilities generator

def build_facility_name(suburb, facility_type):
    """Create a synthetic facility name from suburb and facility type."""
    name_patterns = {
        "Hospital": f"{suburb} Public Hospital",
        "Walk-in Centre": f"{suburb} Walk-in Service",
        "General Practice": f"{suburb} General Practice",
        "Residential Care": f"{suburb} Residential Care Service",
        "Community Health Centre": f"{suburb} Community Health Centre",
        "Pathology Collection Centre": f"{suburb} Pathology Collection Centre",
    }

    return name_patterns[facility_type]



def generate_base_facilities():
    """Generate stable synthetic facility reference data."""
    facilities = []

    # Force two hospital-like facilities so hospital reporting is represented.
    for location in HOSPITAL_LOCATIONS:
        facility_id = f"F{len(facilities) + 1:04d}"
        facility_type = "Hospital"

        facilities.append(
            {
                "facility_id": facility_id,
                "facility_name": build_facility_name(location["suburb"], facility_type),
                "facility_type": facility_type,
                "region": location["region"],
                "suburb": location["suburb"],
                "postcode": location["postcode"],
            }
        )

    # Cover every configured location at least once where possible.
    base_locations = SUBURBS_POSTCODES.copy()
    random.shuffle(base_locations)

    for location in base_locations:
        if len(facilities) >= N_FACILITIES:
            break

        facility_type = weighted_choice(
            NON_HOSPITAL_FACILITY_TYPES,
            [8, 38, 14, 25, 15],
        )

        facility_name = build_facility_name(location["suburb"], facility_type)
        existing_names = {facility["facility_name"] for facility in facilities}

        if facility_name in existing_names:
            continue

        facility_id = f"F{len(facilities) + 1:04d}"

        facilities.append(
            {
                "facility_id": facility_id,
                "facility_name": facility_name,
                "facility_type": facility_type,
                "region": location["region"],
                "suburb": location["suburb"],
                "postcode": location["postcode"],
            }
        )

    # Add extra non-hospital facilities until the target count is reached.
    while len(facilities) < N_FACILITIES:
        location = random.choice(SUBURBS_POSTCODES)
        facility_type = weighted_choice(
            NON_HOSPITAL_FACILITY_TYPES,
            [8, 38, 14, 25, 15],
        )

        facility_name = build_facility_name(location["suburb"], facility_type)
        existing_names = {facility["facility_name"] for facility in facilities}

        if facility_name in existing_names:
            continue

        facility_id = f"F{len(facilities) + 1:04d}"

        facilities.append(
            {
                "facility_id": facility_id,
                "facility_name": facility_name,
                "facility_type": facility_type,
                "region": location["region"],
                "suburb": location["suburb"],
                "postcode": location["postcode"],
            }
        )

    return facilities



# Patients generator
def generate_gender_for_sex(sex):
    """Generate gender with realistic alignment to recorded sex."""
    if sex == "Female":
        return weighted_choice(
            ["Woman", "Non-binary", "Different term", "Prefer not to answer", "Not stated"],
            [94, 2, 1, 1, 2],
        )

    if sex == "Male":
        return weighted_choice(
            ["Man", "Non-binary", "Different term", "Prefer not to answer", "Not stated"],
            [94, 2, 1, 1, 2],
        )

    if sex == "Intersex":
        return weighted_choice(
            ["Non-binary", "Different term", "Woman", "Man", "Prefer not to answer", "Not stated"],
            [35, 25, 10, 10, 10, 10],
        )

    return weighted_choice(
        ["Woman", "Man", "Non-binary", "Different term", "Prefer not to answer", "Not stated"],
        [20, 20, 20, 15, 15, 10],
    )


def generate_base_patients():
    """Generate the full synthetic patient population for the latest snapshot."""
    patients = []

    for index in range(1, N_PATIENTS + 1):
        location = random.choice(SUBURBS_POSTCODES)

        sex = weighted_choice(
            SEX_VALUES,
            [49, 49, 1, 1],
        )


        patient = {
            "patient_id": f"P{index:06d}",
            "age_group": weighted_choice(
                AGE_GROUPS,
                [5, 10, 8, 22, 28, 18, 9],
            ),
            "sex": sex,
            "gender": generate_gender_for_sex(sex),
            "suburb": location["suburb"],
            "postcode": location["postcode"],
            "indigenous_status": weighted_choice(
                INDIGENOUS_STATUS_VALUES,
                [2, 1, 1, 92, 4],
            ),
            "country_of_birth": weighted_choice(
                COUNTRIES_OF_BIRTH,
                [70, 3, 4, 5, 4, 3, 3, 2, 4, 2],
            ),
            "preferred_language": weighted_choice(
                PREFERRED_LANGUAGES,
                [78, 4, 3, 3, 2, 2, 1, 4, 3],
            ),
        }

        patients.append(patient)

    return patients


# Case Generator
INCOMPLETE_FORM_OPTIONAL_FIELDS = [
    "onset_date",
    "exposure_setting",
    "preferred_language",
    "facility_suburb",
    "facility_postcode",
]

def build_case_notification_dates():
    """Create notification dates that align with the 10-day snapshot row counts."""
    notification_dates = []

    first_export_date = EXPORT_DATES[0]
    first_count = ROW_COUNT_PLAN[first_export_date]["cases"]

    for _ in range(first_count):
        notification_dates.append(random_date(EVENT_START_DATE, first_export_date))

    previous_count = first_count

    for export_date in EXPORT_DATES[1:]:
        current_count = ROW_COUNT_PLAN[export_date]["cases"]
        new_records = current_count - previous_count

        for _ in range(new_records):
            notification_dates.append(export_date)

        previous_count = current_count

    return notification_dates


def generate_base_case_intake(base_patients, base_facilities):
    """Generate the full wide case intake export for the latest snapshot."""
    case_rows = []
    notification_dates = build_case_notification_dates()

    for index, notification_date in enumerate(notification_dates, start=1):
        patient = random.choice(base_patients)
        facility = random.choice(base_facilities)

        onset_lag_days = weighted_choice(
            [0, 1, 2, 3, 4, 5, 6, 7, 10, 14],
            [5, 10, 18, 20, 15, 12, 8, 6, 4, 2],
        )
        onset_date = notification_date - timedelta(days=onset_lag_days)

        if onset_date < EVENT_START_DATE:
            onset_date = EVENT_START_DATE

        hospitalised_flag = weighted_choice(["Y", "N"], [10, 90])

        if hospitalised_flag == "Y":
            icu_admission_flag = weighted_choice(["Y", "N"], [15, 85])
        else:
            icu_admission_flag = "N"

        created_at = notification_date

        update_lag_days = weighted_choice(
            [0, 1, 2, 3, 5, 7, 14, 21],
            [20, 20, 18, 15, 12, 8, 5, 2],
        )
        last_updated_at = created_at + timedelta(days=update_lag_days)

        if last_updated_at > EVENT_END_DATE:
            last_updated_at = EVENT_END_DATE

        case_row = {
            "record_id": f"R{index:07d}",
            "case_id": f"C{index:07d}",
            "patient_id": patient["patient_id"],
            "age_group": patient["age_group"],
            "sex": patient["sex"],
            "gender": patient["gender"],
            "patient_suburb": patient["suburb"],
            "patient_postcode": patient["postcode"],
            "indigenous_status": patient["indigenous_status"],
            "country_of_birth": patient["country_of_birth"],
            "preferred_language": patient["preferred_language"],
            "facility_id": facility["facility_id"],
            "facility_name": facility["facility_name"],
            "facility_type": facility["facility_type"],
            "facility_region": facility["region"],
            "facility_suburb": facility["suburb"],
            "facility_postcode": facility["postcode"],
            "notification_date": notification_date.isoformat(),
            "onset_date": onset_date.isoformat(),
            "disease_type": weighted_choice(DISEASE_TYPES, [45, 30, 15, 10]),
            "case_status": weighted_choice(CASE_STATUSES, [10, 20, 35, 25, 10]),
            "hospitalised_flag": hospitalised_flag,
            "icu_admission_flag": icu_admission_flag,
            "outbreak_related_flag": weighted_choice(["Y", "N"], [20, 80]),
            "exposure_setting": random.choice(EXPOSURE_SETTINGS),
            "created_at": created_at.isoformat(),
            "last_updated_at": last_updated_at.isoformat(),
            "data_entry_complete": weighted_choice(["0", "1", "2"], [7, 15, 78]),
        }

        if case_row["data_entry_complete"] == "0":
            fields_to_blank = random.sample(INCOMPLETE_FORM_OPTIONAL_FIELDS, k=random.randint(1, 2))

            for field in fields_to_blank:
                case_row[field] = ""

        case_rows.append(case_row)

    return case_rows


def generate_base_lab_tests(case_intake):
    """Generate the full lab test export for the latest snapshot."""
    lab_rows = []
    previous_test_count = 0

    for export_date in EXPORT_DATES:
        case_count = ROW_COUNT_PLAN[export_date]["cases"]
        test_count = ROW_COUNT_PLAN[export_date]["tests"]
        new_test_count = test_count - previous_test_count
        
        available_cases = case_intake[:case_count]

        for _ in range(new_test_count):
            index = len(lab_rows) + 1
            case_row = random.choice(available_cases)

            notification_date = date.fromisoformat(case_row["notification_date"])
            anchor_date_text = case_row["onset_date"] or case_row["notification_date"]
            anchor_date = date.fromisoformat(anchor_date_text)

            test_lag_days = weighted_choice(
                [0, 1, 2, 3, 4, 5, 7],
                [15, 25, 22, 15, 10, 8, 5],
            )

            test_date = anchor_date + timedelta(days=test_lag_days)

            latest_reasonable_test_date = notification_date + timedelta(days=3)

            if test_date > latest_reasonable_test_date:
                test_date = latest_reasonable_test_date

            if test_date > export_date:
                test_date = export_date

            result_lag_days = weighted_choice(
                [0, 1, 2, 3, 5],
                [25, 45, 20, 8, 2],
            )

            
            result_received_date = test_date + timedelta(days=result_lag_days)
            if result_received_date > export_date:
                result_received_date = export_date


            lab_row = {
                "test_id": f"T{index:07d}",
                "patient_id": case_row["patient_id"],
                "case_id": case_row["case_id"],
                "test_date": test_date.isoformat(),
                "specimen_type": weighted_choice(
                    SPECIMEN_TYPES,
                    [50, 20, 20, 5, 5],
                ),
                "test_type": weighted_choice(
                    TEST_TYPES,
                    [50, 40, 5, 5],
                ),
                "result": weighted_choice(
                    TEST_RESULTS,
                    [20, 70, 3, 7],
                ),
                "lab_name": weighted_choice(
                    LAB_NAMES,
                    [65, 15, 20],
                ),
                "result_received_date": result_received_date.isoformat(),
            }

            lab_rows.append(lab_row)

        previous_test_count = test_count

    return lab_rows


if __name__ == "__main__":
    patients = generate_base_patients()
    facilities = generate_base_facilities()
    case_intake = generate_base_case_intake(patients, facilities)
    lab_tests = generate_base_lab_tests(case_intake)

    print(len(lab_tests))
    print(lab_tests[0])
    print(lab_tests[-1])
