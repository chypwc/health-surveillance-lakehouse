#!/usr/bin/env bash
set -euo pipefail

STORAGE_ACCOUNT="stacthealthsurvchien"
FILE_SYSTEM="health-surveillance-lake"
LOCAL_RAW_ROOT="data/raw"
ADLS_RAW_ROOT="raw"

if ! command -v az >/dev/null 2>&1; then
  echo "Azure CLI is not installed or not available in PATH."
  exit 1
fi

if [ ! -d "$LOCAL_RAW_ROOT" ]; then
  echo "Local raw folder not found: $LOCAL_RAW_ROOT"
  exit 1
fi

echo "Uploading CSV files from $LOCAL_RAW_ROOT to abfss://$FILE_SYSTEM@$STORAGE_ACCOUNT.dfs.core.windows.net/$ADLS_RAW_ROOT"

find "$LOCAL_RAW_ROOT" -type f -name "*.csv" -print0 | while IFS= read -r -d '' file; do
  relative_path="${file#$LOCAL_RAW_ROOT/}"
  adls_path="$ADLS_RAW_ROOT/$relative_path"
  adls_dir="$(dirname "$adls_path")"

  echo "Creating ADLS directory: $adls_dir"
  az storage fs directory create \
    --account-name "$STORAGE_ACCOUNT" \
    --file-system "$FILE_SYSTEM" \
    --name "$adls_dir" \
    --auth-mode login \
    --only-show-errors >/dev/null

  echo "Uploading: $file -> $adls_path"
  az storage fs file upload \
    --account-name "$STORAGE_ACCOUNT" \
    --file-system "$FILE_SYSTEM" \
    --source "$file" \
    --path "$adls_path" \
    --overwrite true \
    --auth-mode login \
    --only-show-errors
done

echo "Upload complete."

echo "Listing uploaded raw files:"
az storage fs file list \
  --account-name "$STORAGE_ACCOUNT" \
  --file-system "$FILE_SYSTEM" \
  --path "$ADLS_RAW_ROOT" \
  --recursive \
  --auth-mode login \
  --output table
