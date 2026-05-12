from config import EXPORT_DATES, RAW_OUTPUT_ROOT, ROW_COUNT_PLAN
from generators import (
    generate_base_case_intake,
    generate_base_facilities,
    generate_base_lab_tests,
    generate_base_patients,
)
from quality_injection import (
    inject_case_intake_quality_issues,
    inject_lab_test_quality_issues
)

from helpers import format_export_date, get_export_folder, write_csv



CASE_INTAKE_FIELDNAMES = [
    "record_id",
    "case_id",
    "patient_id",
    "age_group",
    "sex",
    "gender",
    "patient_suburb",
    "patient_postcode",
    "indigenous_status",
    "country_of_birth",
    "preferred_language",
    "facility_id",
    "facility_name",
    "facility_type",
    "facility_region",
    "facility_suburb",
    "facility_postcode",
    "notification_date",
    "onset_date",
    "disease_type",
    "case_status",
    "hospitalised_flag",
    "icu_admission_flag",
    "outbreak_related_flag",
    "exposure_setting",
    "created_at",
    "last_updated_at",
    "data_entry_complete",
    "batch_date",
]


def write_case_intake_exports(case_intake):
    """Write wide REDCap-style case intake exports for each batch."""
    for export_date in EXPORT_DATES:
        export_folder = get_export_folder(RAW_OUTPUT_ROOT, export_date)
        file_date = format_export_date(export_date)
        output_path = export_folder / f"case_intake_redcap_export_{file_date}.csv"

        row_count = ROW_COUNT_PLAN[export_date]["cases"]
        rows_for_batch = []

        for case_row in case_intake[:row_count]:
            row = case_row.copy()
            row["batch_date"] = export_date.isoformat()
            rows_for_batch.append(row)

        write_csv(output_path, rows_for_batch, CASE_INTAKE_FIELDNAMES)

        print(f"Wrote {len(rows_for_batch)} rows: {output_path}")


# Lab tests 
LAB_TEST_FIELDNAMES = [
    "test_id",
    "patient_id",
    "case_id",
    "test_date",
    "specimen_type",
    "test_type",
    "result",
    "lab_name",
    "result_received_date",
    "batch_date",
]

def write_lab_test_exports(lab_tests):
    """Write REDCap-style lab test exports for each batch."""
    for export_date in EXPORT_DATES:
        export_folder = get_export_folder(RAW_OUTPUT_ROOT, export_date)
        file_date = format_export_date(export_date)
        output_path = export_folder / f"lab_tests_redcap_export_{file_date}.csv"

        row_count = ROW_COUNT_PLAN[export_date]["tests"]
        rows_for_batch = []

        for lab_row in lab_tests[:row_count]:
            row = lab_row.copy()
            row["batch_date"] = export_date.isoformat()
            rows_for_batch.append(row)

        write_csv(output_path, rows_for_batch, LAB_TEST_FIELDNAMES)

        print(f"Wrote {len(rows_for_batch)} rows: {output_path}")



if __name__ == "__main__":
    patients = generate_base_patients()
    facilities = generate_base_facilities()
    case_intake = generate_base_case_intake(patients, facilities)
    case_intake = inject_case_intake_quality_issues(case_intake)

    lab_tests = generate_base_lab_tests(case_intake)
    lab_tests = inject_lab_test_quality_issues(lab_tests)

    write_case_intake_exports(case_intake)
    write_lab_test_exports(lab_tests)

