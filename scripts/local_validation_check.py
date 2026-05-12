import csv
from collections import Counter
from pathlib import Path


BATCH_DATE = "2026-05-10"

RAW_BATCH_FOLDER = Path("data/raw") / f"redcap_export_date={BATCH_DATE}"

CASE_INTAKE_FILE = RAW_BATCH_FOLDER / "case_intake_redcap_export_20260510.csv"
LAB_TESTS_FILE = RAW_BATCH_FOLDER / "lab_tests_redcap_export_20260510.csv"

VALID_CASE_STATUSES = {
    "New",
    "Under investigation",
    "Confirmed",
    "Recovered",
    "Closed",
}

VALID_TEST_RESULTS = {
    "Positive",
    "Negative",
    "Inconclusive",
    "Pending",
}


def read_csv(path):
    with path.open("r", encoding="utf-8", newline="") as handle:
        return list(csv.DictReader(handle))


def main():
    case_rows = read_csv(CASE_INTAKE_FILE)
    lab_rows = read_csv(LAB_TESTS_FILE)

    case_id_counts = Counter(row["case_id"] for row in case_rows if row["case_id"])
    case_lookup = {
        row["case_id"]: row
        for row in case_rows
        if row["case_id"]
    }

    results = []

    results.append(
        {
            "dataset_name": "case_intake",
            "rule_name": "Missing patient_id",
            "failed_records": sum(1 for row in case_rows if not row["patient_id"]),
            "severity": "High",
        }
    )

    results.append(
        {
            "dataset_name": "case_intake",
            "rule_name": "Duplicate case_id",
            "failed_records": sum(1 for _, count in case_id_counts.items() if count > 1),
            "severity": "High",
        }
    )

    results.append(
        {
            "dataset_name": "case_intake",
            "rule_name": "Duplicate case_id rows",
            "failed_records": sum(count for _, count in case_id_counts.items() if count > 1),
            "severity": "High",
        }
    )

    results.append(
        {
            "dataset_name": "case_intake",
            "rule_name": "Future notification_date",
            "failed_records": sum(1 for row in case_rows if row["notification_date"] > BATCH_DATE),
            "severity": "High",
        }
    )

    results.append(
        {
            "dataset_name": "case_intake",
            "rule_name": "Invalid case_status",
            "failed_records": sum(
                1 for row in case_rows
                if row["case_status"] not in VALID_CASE_STATUSES
            ),
            "severity": "Medium",
        }
    )

    results.append(
        {
            "dataset_name": "case_intake",
            "rule_name": "ICU without hospitalisation",
            "failed_records": sum(
                1 for row in case_rows
                if row["icu_admission_flag"] == "Y"
                and row["hospitalised_flag"] != "Y"
            ),
            "severity": "Medium",
        }
    )

    results.append(
        {
            "dataset_name": "case_intake",
            "rule_name": "Missing facility fields",
            "failed_records": sum(
                1 for row in case_rows
                if not row["facility_id"] or not row["facility_name"]
            ),
            "severity": "High",
        }
    )

    results.append(
        {
            "dataset_name": "lab_tests",
            "rule_name": "Missing patient_id",
            "failed_records": sum(1 for row in lab_rows if not row["patient_id"]),
            "severity": "High",
        }
    )

    results.append(
        {
            "dataset_name": "lab_tests",
            "rule_name": "Invalid test result",
            "failed_records": sum(
                1 for row in lab_rows
                if row["result"] not in VALID_TEST_RESULTS
            ),
            "severity": "Medium",
        }
    )

    results.append(
        {
            "dataset_name": "lab_tests",
            "rule_name": "Result received before test_date",
            "failed_records": sum(
                1 for row in lab_rows
                if row["result_received_date"] < row["test_date"]
            ),
            "severity": "Medium",
        }
    )

    test_before_onset_count = 0

    for lab_row in lab_rows:
        case_row = case_lookup.get(lab_row["case_id"])

        if not case_row:
            continue

        onset_date = case_row["onset_date"]

        if onset_date and lab_row["test_date"] < onset_date:
            test_before_onset_count += 1

    results.append(
        {
            "dataset_name": "lab_tests",
            "rule_name": "Test date before onset_date",
            "failed_records": test_before_onset_count,
            "severity": "Medium",
        }
    )

    print("dataset_name,rule_name,failed_records,severity")

    for result in results:
        print(
            f"{result['dataset_name']},"
            f"{result['rule_name']},"
            f"{result['failed_records']},"
            f"{result['severity']}"
        )


if __name__ == "__main__":
    main()
