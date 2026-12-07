# VPS-Configs

Version-controlled configuration files for VPS monitoring, reverse proxies, systemd services, and system-level email alerts.

> **Note:** Never commit real passwords, App Passwords, or private keys to this repository. Use `*.template` files and populate secrets directly on the server.

## Structure

- `nginx/` — Nginx virtual host configurations (`monitor.137.74.114.207.nip.io`, `status.137.74.114.207.nip.io`)
- `systemd/` — Systemd service units (`beszel-hub.service`, `beszel-agent.service`, `vps-boot-alert.service`)
- `alerts/` — Email relay template (`msmtprc.template`) and alert scripts (SSH login, boot notification, disk/SSL health check)
