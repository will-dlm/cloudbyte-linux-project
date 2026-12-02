#!/bin/bash
# analyse-logs.sh
# Purpose:
# Author: Willian Jorge Mainardi Fardin
# Usage:

set -eo pipefail

# ---- Sudo Guard ---------------------------------------------------------
if [ "$EUID" -ne 0 ]; then
    echo "ERROR: analyse-logs.sh must be run as root."
    echo "Hint: sudo bash $0"
    exit 1
fi

DATE=$(date +"%Y-%m-%d %H:%M:%S")
REPORTS_FILE=/logs/reports/log-analysis-$DATE.txt
LOG_DIR=/logs/cloudbyte-app.log
{
echo "SOURCE: "$LOG_DIR""
echo " ==== SEVERITY COUNT === "
awk '{ print $3 }' "$LOG_DIR" | sort | uniq -c | sort -rn 

echo " === BUSIEST HOURS === "
awk '{ print $2 }' "$LOG_DIR" | cut -c1-2 | sort | uniq -c | sort -rn | head -3

echo " === CRITICAL ENTRIES === "
grep '\[CRITICAL\]' $LOG_DIR || echo "(none)" 
} | tee "$REPORTS_FILE"


#TODO
# count by severity sections. The first of three report sections.
# Busiest hour - sort by time
# CRITICAL-entries. List all of them
# each three sections of the output must contain a header with data type and count

#/logs/cloudbyte-app.log | cut -c1-2 | sort | uniq -c | sort -rn | head -1
