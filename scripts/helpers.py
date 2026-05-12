from datetime import timedelta
import csv
import random


def random_date(start_date, end_date):
    """Return a random date between start_date and end_date, inclusive."""
    days_between = (end_date - start_date).days
    return start_date + timedelta(days=random.randint(0, days_between))


def weighted_choice(values, weights):
    """Return one value using weighted probability."""
    return random.choices(values, weights=weights, k=1)[0]


def format_export_date(export_date):
    """Return YYYYMMDD string for file names."""
    return export_date.strftime("%Y%m%d")


def get_export_folder(raw_output_root, export_date):
    """Return folder path for one export batch."""
    return raw_output_root / f"redcap_export_date={export_date.isoformat()}"


def write_csv(path, rows, fieldnames):
    """Write a list of dictionaries to CSV."""
    path.parent.mkdir(parents=True, exist_ok=True)

    with path.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.DictWriter(handle, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(rows)