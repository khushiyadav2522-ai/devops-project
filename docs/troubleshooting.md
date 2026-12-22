# Troubleshooting Log

## Problem A: Application stopped
- Symptom: `curl -i http://127.0.0.1/health` returned `502 Bad Gateway`.
- How I checked: `systemctl status webapp` showed `inactive (dead)`, and `/var/log/nginx/error.log` logged a connection refusal to `127.0.0.1:5000`.
- Cause: `webapp.service` was stopped.
- Fix: Ran `sudo systemctl start webapp` and verified `200 OK` on `/health`.

## Problem B: Port 80 blocked in firewall
- Symptom: HTTP port 80 was removed from allowed `ufw` rules (blocking external/browser access on port 80).
- How I checked: `sudo ufw status` showed `80/tcp` missing.
- Cause: Firewall rule `80/tcp` was deleted.
- Fix: Ran `sudo ufw allow 80/tcp` and confirmed the rule returned in `ufw status`.
- WSL2 note: Loopback `127.0.0.1` checks in WSL2 can still succeed even when `ufw` blocks external port 80 traffic.
