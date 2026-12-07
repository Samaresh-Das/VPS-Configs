#!/bin/bash
# Triggered by PAM pam_exec on SSH session open.

if [ "$PAM_TYPE" != "open_session" ]; then
    exit 0
fi

ALERT_SCRIPT="/home/samar/VPS-Configs/alerts/vps-alert.sh"
[ -x "$ALERT_SCRIPT" ] || exit 0

HOST=$(hostname)
DATE_STR=$(date -u +"%Y-%m-%d %H:%M:%S UTC")
RHOST="${PAM_RHOST:-unknown}"
USER_NAME="${PAM_USER:-unknown}"
SERVICE_NAME="${PAM_SERVICE:-sshd}"

BODY="SSH login detected on $HOST

User:    $USER_NAME
From IP: $RHOST
Service: $SERVICE_NAME
Time:    $DATE_STR"

# Run in background so login is never delayed
"$ALERT_SCRIPT" "SSH Login: $USER_NAME from $RHOST" "$BODY" &
exit 0
