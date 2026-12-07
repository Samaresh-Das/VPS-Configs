#!/bin/bash
# Helper to send VPS alert emails via msmtp.
# Usage: vps-alert.sh "Subject" "Body"

SUBJECT="$1"
BODY="$2"
CONFIG="/etc/msmtprc"

if [ ! -f "$CONFIG" ]; then
    exit 0
fi

# Skip silently if placeholder credentials have not been replaced yet
if grep -q "YOUR_GMAIL@gmail.com\|YOUR_16_CHAR_APP_PASSWORD" "$CONFIG" 2>/dev/null; then
    exit 0
fi

TO_ADDR=$(awk '/^from[[:space:]]+/ {print $2; exit}' "$CONFIG")
if [ -z "$TO_ADDR" ]; then
    exit 0
fi

{
    echo "To: $TO_ADDR"
    echo "From: VPS Alerts <$TO_ADDR>"
    echo "Subject: [VPS $(hostname)] $SUBJECT"
    echo "Content-Type: text/plain; charset=UTF-8"
    echo ""
    printf "%s\n" "$BODY"
} | /usr/bin/msmtp -t >/dev/null 2>&1 || true
