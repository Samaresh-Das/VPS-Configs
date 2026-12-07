#!/bin/bash
# Helper to send styled HTML VPS alert emails via msmtp.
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

FROM_ADDR=$(awk '/^from[[:space:]]+/ {print $2; exit}' "$CONFIG")
if [ -z "$FROM_ADDR" ]; then
    exit 0
fi

TO_ADDR="$FROM_ADDR"
if [ -f /etc/vps-alert-recipient ]; then
    CUSTOM_TO=$(tr -d '[:space:]' < /etc/vps-alert-recipient)
    [ -n "$CUSTOM_TO" ] && TO_ADDR="$CUSTOM_TO"
fi

# Pick badge color based on alert type
BADGE_BG="#2563eb"
BADGE_TEXT="INFO"
case "$SUBJECT" in
    *High*|*Expiring*|*Error*|*Crash*|*Down*)
        BADGE_BG="#dc2626"
        BADGE_TEXT="ALERT"
        ;;
    *SSH*|*Boot*)
        BADGE_BG="#d97706"
        BADGE_TEXT="SECURITY"
        ;;
esac

html_escape() {
    printf '%s' "$1" | sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'
}

ESC_SUBJECT=$(html_escape "$SUBJECT")
ESC_BODY=$(html_escape "$BODY")
TIMESTAMP=$(date -u +"%Y-%m-%d %H:%M:%S UTC")
HOST=$(hostname)

{
    echo "To: $TO_ADDR"
    echo "From: MyVPS-OVH Alerts <$FROM_ADDR>"
    echo "Subject: [MyVPS-OVH] $SUBJECT"
    echo "MIME-Version: 1.0"
    echo "Content-Type: text/html; charset=UTF-8"
    echo ""
    cat <<HTML
<!DOCTYPE html>
<html>
<body style="margin:0;padding:24px;background-color:#f1f5f9;font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,Helvetica,Arial,sans-serif;color:#0f172a;">
  <table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="max-width:560px;margin:0 auto;background:#ffffff;border-radius:12px;overflow:hidden;border:1px solid #e2e8f0;box-shadow:0 4px 12px rgba(15,23,42,0.06);">
    <tr>
      <td style="background:linear-gradient(135deg,#0f172a 0%,#1e293b 100%);padding:20px 24px;">
        <span style="display:inline-block;padding:3px 10px;border-radius:999px;background-color:$BADGE_BG;color:#ffffff;font-size:11px;font-weight:700;letter-spacing:0.6px;text-transform:uppercase;">$BADGE_TEXT</span>
        <div style="margin-top:10px;font-size:18px;font-weight:700;color:#f8fafc;">$ESC_SUBJECT</div>
        <div style="margin-top:4px;font-size:12px;color:#94a3b8;">MyVPS-OVH &bull; $HOST &bull; $TIMESTAMP</div>
      </td>
    </tr>
    <tr>
      <td style="padding:24px;">
        <div style="background:#f8fafc;border:1px solid #e2e8f0;border-left:4px solid $BADGE_BG;border-radius:8px;padding:14px 16px;font-family:ui-monospace,SFMono-Regular,Menlo,Monaco,Consolas,monospace;font-size:13px;line-height:1.6;color:#1e293b;white-space:pre-wrap;">$ESC_BODY</div>
      </td>
    </tr>
    <tr>
      <td style="padding:0 24px 20px 24px;font-size:12px;color:#64748b;">
        <div style="border-top:1px solid #e2e8f0;padding-top:14px;">
          Quick links:
          <a href="https://monitor.137.74.114.207.nip.io" style="color:#2563eb;text-decoration:none;font-weight:600;">Beszel</a> &middot;
          <a href="https://status.137.74.114.207.nip.io" style="color:#2563eb;text-decoration:none;font-weight:600;">Uptime Kuma</a> &middot;
          <a href="https://137.74.114.207.nip.io" style="color:#2563eb;text-decoration:none;font-weight:600;">Cockpit</a>
        </div>
      </td>
    </tr>
  </table>
</body>
</html>
HTML
} | /usr/bin/msmtp -t >/dev/null 2>&1 || true
