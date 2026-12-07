#!/bin/bash
# Periodic resource and SSL expiry check (intended for cron every 15 minutes).

ALERT_SCRIPT="/home/samar/VPS-Configs/alerts/vps-alert.sh"
[ -x "$ALERT_SCRIPT" ] || exit 0

STATE_DIR="/tmp/vps-alert-state"
mkdir -p "$STATE_DIR"

should_notify() {
    local key="$1"
    local file="$STATE_DIR/$key"
    local now
    now=$(date +%s)
    if [ -f "$file" ]; then
        local last
        last=$(cat "$file" 2>/dev/null || echo 0)
        # Throttle repeat alerts for the same condition to once every 24 hours
        if [ $((now - last)) -lt 86400 ]; then
            return 1
        fi
    fi
    echo "$now" > "$file"
    return 0
}

# 1. Disk usage check (> 85%)
DISK_PCT=$(df -P / | awk 'NR==2 {gsub("%",""); print $5}')
if [ -n "$DISK_PCT" ] && [ "$DISK_PCT" -ge 85 ]; then
    if should_notify "disk_high"; then
        "$ALERT_SCRIPT" "High Disk Usage (${DISK_PCT}%)" "Root filesystem / is at ${DISK_PCT}% capacity on $(hostname)."
    fi
else
    rm -f "$STATE_DIR/disk_high"
fi

# 2. RAM usage check (> 85%)
MEM_PCT=$(free | awk '/^Mem:/ {printf "%.0f", $3/$2 * 100}')
if [ -n "$MEM_PCT" ] && [ "$MEM_PCT" -ge 85 ]; then
    if should_notify "mem_high"; then
        "$ALERT_SCRIPT" "High RAM Usage (${MEM_PCT}%)" "Memory usage is at ${MEM_PCT}% on $(hostname)."
    fi
else
    rm -f "$STATE_DIR/mem_high"
fi

# 3. SSL certificate expiry check (< 14 days)
for cert in /etc/letsencrypt/live/*/fullchain.pem; do
    [ -f "$cert" ] || continue
    domain=$(basename "$(dirname "$cert")")
    end_date=$(openssl x509 -enddate -noout -in "$cert" 2>/dev/null | cut -d= -f2)
    [ -n "$end_date" ] || continue
    end_ts=$(date -d "$end_date" +%s 2>/dev/null || echo 0)
    now_ts=$(date +%s)
    days_left=$(( (end_ts - now_ts) / 86400 ))
    if [ "$days_left" -lt 14 ]; then
        if should_notify "ssl_${domain}"; then
            "$ALERT_SCRIPT" "SSL Expiring Soon: $domain (${days_left}d)" "Let's Encrypt certificate for $domain expires in $days_left days ($end_date)."
        fi
    else
        rm -f "$STATE_DIR/ssl_${domain}"
    fi
done
