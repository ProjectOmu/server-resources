#!/bin/bash

# Purpose: Delete files older than a set retention period.

# Script Configuration
DRY_RUN=true
WEBHOOK_SEND=0 # Set to 1 for when it starts, 2 for when it finishes, and 3 for both. Leave 0 for no webhook notifications.

# Set CPU affinity. You should adjust the CPU cores based on your system's configuration.
taskset -cp 14-15 $$ 2>/dev/null || true

# Configuration
RETENTION="2 week" # 1 month, 1 week, 1 year, etc. Retention period and others are truncated.
FOLDERS=(
    "folder1"
    "folder2"
    "folder3"
)

# Set your Webhook URL and message(s). Leaving either empty will disable the webhook notification.
WEBHOOK_NAME="Replays Cleanup"
WEBHOOK_URL=""
WEBHOOK_START_MESSAGE=""
WEBHOOK_FINISH_MESSAGE=""

# Set cutoff date and log.
CUTOFF_DATE=$(date -d "$RETENTION ago" "+%Y-%m-%d %H:%M:%S") || {
    echo "ERROR: Invalid retention period format: $RETENTION"
    exit 1
}

echo "Retention Period: $RETENTION"
echo "Cutoff Date: $CUTOFF_DATE"

# Begin Deletion
echo "[$(date)] Starting File Cleanup"

# Report to Webhook.
if [[ "$WEBHOOK_SEND" -eq 1 || "$WEBHOOK_SEND" -eq 3 ]]; then
    if [[ -n "$WEBHOOK_URL" && -n "$WEBHOOK_START_MESSAGE" ]]; then
        echo "[$(date)] Sending Starting Webhook Notification"
        
        if curl -fsS --max-time 15 \
            -H 'Content-type: application/json' \
            -d "$(jq -n --arg text "$WEBHOOK_START_MESSAGE" \
              --arg date "$(date)" \
              --arg name "$WEBHOOK_NAME" \
              '{username: $name, content: "[\($date)] \($text)"}')" \
            "$WEBHOOK_URL"; then

            echo "[$(date)] Starting Webhook Notification Sent"
        else
            echo "[$(date)] ERROR: Failed to send starting webhook notification"
        fi
    fi
fi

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

# Report to Webhook.
if [[ "$WEBHOOK_SEND" -eq 2 || "$WEBHOOK_SEND" -eq 3 ]]; then
    if [[ -n "$WEBHOOK_URL" && -n "$WEBHOOK_FINISH_MESSAGE" ]]; then
        echo "[$(date)] Sending Webhook Notification"
        if curl -fsS --max-time 15 \
            -H 'Content-type: application/json' \
            -d "$(jq -n --arg text "$WEBHOOK_FINISH_MESSAGE" \
              --arg date "$(date)" \
              --arg name "$WEBHOOK_NAME" \
              '{username: $name, content: "[\($date)] \($text)"}')" \
            "$WEBHOOK_URL"; then
            
            echo "[$(date)] Webhook Notification Sent"
        else
            echo "[$(date)] ERROR: Failed to send webhook notification"
        fi
    fi
fi