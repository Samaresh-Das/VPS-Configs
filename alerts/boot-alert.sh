#!/bin/bash
# Triggered at system boot by vps-boot-alert.service.

ALERT_SCRIPT="/home/samar/VPS-Configs/alerts/vps-alert.sh"
[ -x "$ALERT_SCRIPT" ] || exit 0

HOST=$(hostname)
DATE_STR=$(date -u +"%Y-%m-%d %H:%M:%S UTC")
KERNEL=$(uname -r)

BODY="VPS $HOST has booted / rebooted.

Time:   $DATE_STR
Kernel: $KERNEL"

"$ALERT_SCRIPT" "VPS Booted / Rebooted" "$BODY"
