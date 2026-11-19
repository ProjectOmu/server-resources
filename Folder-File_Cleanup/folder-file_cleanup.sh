#!/bin/bash

# Purpose: Delete files older than a set retention period.
DRY_RUN=true

# Set CPU affinity. You should adjust the CPU cores based on your system's configuration.
taskset -cp 14-15 $$ 2>/dev/null || true

# Configuration
RETENTION="2 week" # 1 month, 1 week, 1 year, etc. Retention period and others are truncated.

FOLDERS=(
    "folder1"
    "folder2"
    "folder3"
)

# Set cutoff date and log.
CUTOFF_DATE=$(date -d "$RETENTION ago" "+%Y-%m-%d %H:%M:%S") || {
    echo "ERROR: Invalid retention period format: $RETENTION"
    exit 1
}

echo "Retention Period: $RETENTION"
echo "Cutoff Date: $CUTOFF_DATE"

# Begin Deletion
echo "[$(date)] Starting File Cleanup"

for FOLDER in "${FOLDERS[@]}"; do
    (
        # Check folder exists.
        if [[ ! -d "$FOLDER" ]]; then
            echo "ERROR: Directory does not exist: $FOLDER"
            exit 1
        fi

        echo "------------------------------"
        echo "Processing Folder: $FOLDER"
        echo "------------------------------"

        # Check dry run condition.
        if [[ "$DRY_RUN" == true ]]; then
            find "$FOLDER" -type f ! -newermt "$CUTOFF_DATE" -print
        else
            find "$FOLDER" -type f ! -newermt "$CUTOFF_DATE" -print -delete
        fi
    ) &
done

wait
echo "[$(date)] File Cleanup Finished"
