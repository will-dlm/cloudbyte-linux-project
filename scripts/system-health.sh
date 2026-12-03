#!/bin/bash
# system-health.sh: snapshots CloudByte server health into a timestamped report.
# Author: Willian Jorge Mainardi Fardin
# Created: 2026-12-03
# Purpose: Capture uptime/load, memory, disk, the top processes, service status,
#	   and logged-in users; format with printf; write to /logs/health-reports/
#	   and print it. (Alerts and archiving added in later steps.)
# Usage: sudo bash system-health.sh

set -eo pipefail

# --- Sudo guard ---------------------------------------------------------------
if [ "$EUID" -ne 0 ]; then
	echo "Error: system-health.sh must be run as root (it writes to /logs)."
	echo "Hint: sudo bash $0"
fi


# --- Config -------------------------------------------------------------------
REPORT_DIR=/logs/health-reports
ARCHIVE_DIR="$REPORT_DIR/archive"
mkdir -p "$ARCHIVE_DIR"
REPORT="$REPORT_DIR/health-$(date +%F-%H%M%S).txt"
SERVICES="crond sshd"
DISK_THRESHOLD=80

# --- Argument parsing ---------------------------------------------------------
while [ $# -gt 0 ]; do
    case "$1" in
        --threshold)
            DISK_THRESHOLD="$2"
	    #echo "Disk threshold set to $DISK_THRESHOLD"
            shift 2
        ;;
        --service)
            SERVICES="$SERVICES $2"
            #echo "Checking services $SERVICES"
            shift 2
        ;;
        -h|--help)
            grep '^# Usage:' "$0" | sed 's/^# //'
            exit 0
        ;;
        *)
            echo "Error: unknown argument '$1'." >&2
            exit 1
        ;;
    esac
done

# --- Report --------------------------------------------------------------------
{
printf '\n\n'
printf '%s %s %s\n' "=== CloudByte system health: " "$(date +%a" "%b" "%d" "%H:%M:%S" "%Z" "%Y)" "==="
printf '\n'
printf  "Host: %s\n" "$(hostname)"
printf '\n\n'

printf '%s\n' "--- Uptime and load ---"
printf '\n'
uptime
printf '\n'

printf '%s\n' "--- Memory ---"
printf '\n'
free -h
printf '\n'

printf '%s\n' "--- Disk ---"
printf '\n'
df -h
printf '\n'

printf '%s\n' "--- Top processes by CPU ---"
printf '\n'
ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -6
printf '\n'

printf '%s\n' "--- Services ---"
printf '\n'
for svc in $SERVICES; do
	printf '%-12s %s\n' "$svc" "$(systemctl is-active "$svc")"
done
printf '\n'

printf '%s\n' "--- Logged-in users ---"
printf '\n'
who
printf '\n'

printf '%s\n' "--- Alerts ---"
printf '\n'
counter=0

disk_use=$(df --output=pcent / | tail -1 | tr -d ' %')
zombies=$(ps -eo stat= | grep -c '^Z' || true)

for svc in $SERVICES; do
	if ! systemctl is-active --quiet "$svc"; then
		printf '%s\n' "ALERT: $svc is down."
	fi
done

if [ $disk_use -gt $DISK_THRESHOLD ]; then
	printf '%s\n' "ALERT: Disk at $DISK_THRESHOLD% storage limit."
	counter=$((counter + 1))
fi

if [ $zombies -gt 0 ]; then
	printf '%s\n' "ALERT: Zombie services found"
	counter=$((counter + 1))
fi

if [ $counter = 0 ]; then
	printf '%s\n' "No alerts. All check within thresholds."
fi
printf '\n'
} | tee "$REPORT"

# --- Archive reports olders than a week ---------------------------------
find "$REPORT_DIR" -maxdepth 1 -name 'health-*.txt' -mtime +7 -exec mv {} "$ARCHIVE_DIR"/ \;
