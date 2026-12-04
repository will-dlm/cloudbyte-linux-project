#!/bin/bash
# admin-menu.sh: Cloudbyte Solutions / sysadmin menu
# Author: Willian Jorge Mainardi Fardin
# Created: 2026-12-04
# Purpose: Interactive menu to access all the available programs under /scripts
# Usage: sudo bash admin-menu.sh


set -eo pipefail

# ---- Help -------------------------------------------------------------------
while [ $# -gt 0 ]; do
    case "$1" in
        --help|-h)
            grep '^# Usage:' "$0"
            shift 2
        ;;
     esac
done


# ---- sudo guard --------------------------------------------------------------
if [ "$EUID" -ne 0 ]; then
    echo "error: this script must be run as root."
    echo "try: sudo bash $0 $*"
    exit 1
fi

TOOLS_PATH="/home/ec2-user/cloud-course/linux-project/scripts/"


# ---- Check on scripts path -------------------------------------------------
if [ ! -d $TOOLS_PATH ]; then
	echo "Scripts folder missing"
	exit 1
fi

# ---- Check and Run guard ---------------------------------------------
script_check(){

if [ ! -f $TOOLS_PATH"$1" ]; then
	echo "ERROR: tool isn't installed"
else
	echo "program available"

	if [ "$#" -gt 1 ]; then
		script_run "$TOOLS_PATH" "$1" "$2"
		#echo "$1 $2"
	else
		script_run "$TOOLS_PATH" "$1"
		#echo "$1"
	fi
fi
}

script_run(){
	bash "$1""$2" "${@:3}"
}


# ---- Interactive menu -------------------------------------------------------
while true; do
    echo ""
    echo "1) onboard-user.sh (interactive)"
    echo "2) backup-shared.sh"
    echo "3) cleanup-backups.sh (preview mode)"
    echo "4) log-generator.sh"
    echo "5) analyse-logs.sh"
    echo "6) system-health.sh"
    echo "0) Quit"
    read -rp "Choose: " choice || break
    case "$choice" in
        1) script_check onboard-user.sh	;;
        2) script_check backup-shared.sh ;;
	3) script_check cleanup-backups.sh --preview ;;
	4) script_check log-generator.sh ;;
	5) script_check analyse-logs.sh ;;
	6) script_check system-health.sh ;;
        0) echo "Bye."; break ;;
        *) echo "ERROR: invalid choice: $choice" ;;
    esac
done
