def inject_case_intake_quality_issues(case_intake):
    """Inject known case intake data quality issues for validation testing."""

    # Appears from the 2026-05-02 snapshot onward: missing patient_id.
    for index in range(18500, 18510):
        case_intake[index]["patient_id"] = ""


    # Appears from the 2026-05-03 snapshot onward: duplicated case_id
    for index in range(18700, 18710):
        case_intake[index]["case_id"] = case_intake[100]["case_id"]

    # Appears from the 2026-05-04 snapshot onward: future notification_date
    for index in range(18900, 18910):
        case_intake[index]["notification_date"] = "2030-01-01"

     # Appears from the 2026-05-05 snapshot onward: invalid case_status.
    for index in range(19100, 19110):
        case_intake[index]["case_status"] = "recoveringgg"

    # Appears from the 2026-05-06 snapshot onward: ICU admission without hospitalisation.
    for index in range(19250, 19260):
        case_intake[index]["hospitalised_flag"] = "N"
        case_intake[index]["icu_admission_flag"] = "Y"

    # Appears from the 2026-05-07 snapshot onward: missing facility fields.
    for index in range(19400, 19410):
        case_intake[index]["facility_id"] = ""
        case_intake[index]["facility_name"] = ""
    

    return case_intake


def inject_lab_test_quality_issues(lab_tests):
    """Inject known lab test data quality issues for validation testing."""

    # Appears from the 2026-05-08 snapshot onward: missing patient_id.
    for index in range(39100, 39110):
        lab_tests[index]["patient_id"] = ""

    # Appears from the 2026-05-08 snapshot onward: invalid test result.
    for index in range(39110, 39125):
        lab_tests[index]["result"] = "unknown_positive"

    # Appears from the 2026-05-09 snapshot onward: result received before test date.
    for index in range(39400, 39410):
        lab_tests[index]["result_received_date"] = "2025-01-01"

    # Appears from the 2026-05-09 snapshot onward: test before symptom onset.
    # This uses an early artificial date. The SQL validation will compare test_date
    # to onset_date after joining lab tests to case intake on case_id.
    for index in range(39410, 39425):
        lab_tests[index]["test_date"] = "2025-01-01"

    return lab_tests
