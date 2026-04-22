#!/bin/bash

PROJECT_DIR="$HOME/project"
BACKUP_DIR="$HOME/backup"
DATE=$(date +"%Y-%m-%d")
DEST="$BACKUP_DIR/backup_$DATE"

REPORT="report.txt"
LOG="cleanup.log"

mkdir -p "$DEST"

echo "===== Cleanup Report - $DATE =====" > "$REPORT"
echo "Log started at $(date)" >> "$LOG"

MOVED=0
DELETED=0
SPACE_CLEARED=0
ERRORS=0

# MOVE FILES
while IFS= read -r file
do
    REL_PATH="${file#$PROJECT_DIR/}"
    DEST_PATH="$DEST/$(dirname "$REL_PATH")"

    mkdir -p "$DEST_PATH"

    if mv -n "$file" "$DEST_PATH/" 2>>"$LOG"; then
        SIZE=$(du -b "$DEST_PATH/$(basename "$file")" | cut -f1)
        SPACE_CLEARED=$((SPACE_CLEARED + SIZE))
        echo "Moved: $file" >> "$REPORT"
        MOVED=$((MOVED + 1))
    else
        echo "Error moving: $file" >> "$REPORT"
        ERRORS=$((ERRORS + 1))
    fi
done < <(find "$PROJECT_DIR" \( -name "*.log" -o -name "*.zip" \) -type f -mtime +30)

# DELETE TMP FILES
while IFS= read -r file
do
    SIZE=$(du -b "$file" | cut -f1)

    if rm "$file" 2>>"$LOG"; then
        SPACE_CLEARED=$((SPACE_CLEARED + SIZE))
        echo "Deleted: $file" >> "$REPORT"
        DELETED=$((DELETED + 1))
    else
        echo "Error deleting: $file" >> "$REPORT"
        ERRORS=$((ERRORS + 1))
    fi
done < <(find "$PROJECT_DIR" -name "*.tmp" -type f -mtime +7)

# SUMMARY
echo "------------------------" >> "$REPORT"
echo "Files Moved: $MOVED" >> "$REPORT"
echo "Files Deleted: $DELETED" >> "$REPORT"
echo "Total Space Cleared: $SPACE_CLEARED bytes" >> "$REPORT"
echo "Errors: $ERRORS" >> "$REPORT"

echo "Cleanup finished at $(date)" >> "$LOG"
