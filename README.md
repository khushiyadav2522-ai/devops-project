# DevOps 1 Project (STDE202)

## Purpose
Deploy a Python web app behind nginx, secure it, monitor it and make the setup reproducible.

## Architecture
    Client -> UFW (22, 80, 443) -> nginx (80/443) -> app.py (127.0.0.1:5000, user: webapp)

## Setup
1. Use Ubuntu 24.04 with systemd enabled.
2. Add your SSH public key to ~/.ssh/authorized_keys.
3. Clone the repo and enter it:

       git clone https://github.com/khushiyadav2522-ai/devops-project
       cd devops-project

4. Run: sudo bash scripts/setup.sh
5. Test: curl -k https://127.0.0.1/health

## Configuration
APP_PORT and APP_NAME are set in /opt/webapp/config/app.env.
If you change the port, update the nginx config too.

## Monitoring
Run ./scripts/healthcheck.sh (log: ~/webapp-health.log).

## Folders
app/ (code), config/ (service, nginx, env example), scripts/, docs/
