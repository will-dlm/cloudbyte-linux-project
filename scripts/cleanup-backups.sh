#!/bin/bash
# cleanup-backups.sh: Cloudbyte Solutions / backups cleanup automation
# Author: Willian Jorge Mainardi Fardin
# Created: 2026-11-27
# Purpose: Periodicaly remove backup files older than seven days
# Usage: sudo bash cleanup-backups.sh

set -eo pipefail

# ---- Config ----------------------------------------------------------------
BACKUP_DIR=/shared/backups
RETENTION_DAYS=7
PREVIEW=false

# ---- Sudo Guard ------------------------------------------------------------
if [ "$EUID" -ne 0 ]; then
    echo 'ERROR: cleanup-backups.sh must be run as root.'
    echo "Hint: sudo bash $0"
    exit 1
fi

# ---- Argument Parsing ------------------------------------------------------
while [ $# -gt 0 ]; do
    case "$1" in
        --preview)
            PREVIEW=true
            echo 'PREVIEW MODE'
            shift
            ;;
        -h|--help)
            cat <<'EOF' 
            cleanup-backups.sh: delete backup archives older than 7 days
            Usage:
                sudo bash cleanup.backups.sh                Delete archives older than 7 days
                sudo bash cleanup-backups.sh --preview      Lists what would be deleted, do not delete
        
EOF
            exit 0
            ;;
        *)
            echo "Error: unknown argument '$1'"
            echo "Hint: sudo bash cleanup-backups.sh --help"
            exit 2
            ;;
    esac
done



# ---- Run Cleanup -----------------------------------------------------------
if [ "$PREVIEW" = true ]; then
    echo "Preview: archives older than $RETENTION_DAYS days that would be removed"
    find "$BACKUP_DIR" -name '*.tar.gz' -mtime +"$RETENTION_DAYS" -print
    count=$(find "$BACKUP_DIR" -name '*.tar.gz' -mtime +"$RETENTION_DAYS" | wc -l)
    echo "Preview: would remove $count archives(s)."
else
    count=$(find "$BACKUP_DIR" -name '*.tar.gz' -mtime +"$RETENTION_DAYS" | wc -l)
    find "$BACKUP_DIR" -name '*.tar.gz' -mtime +"$RETENTION_DAYS" -delete
    echo "Cleanup: removed $count archive(s) older than $RETENTION_DAYS days."
fi