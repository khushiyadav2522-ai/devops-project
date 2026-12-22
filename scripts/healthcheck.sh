#!/usr/bin/env bash
set -uo pipefail

LOG="${LOG:-$HOME/webapp-health.log}"
URL="${URL:-http://127.0.0.1/health}"
LIMIT="${LIMIT:-80}"
STATUS=0

log() {
  echo "$(date '+%F %T') $1" | tee -a "$LOG"
}

check() {
  if [ "$2" -ge "$LIMIT" ]; then
    log "WARNING $1 usage ${2}%"
    STATUS=1
  else
    log "OK $1 usage ${2}%"
  fi
}

disk=$(df --output=pcent / | tail -1 | tr -dc '0-9')
mem=$(free | awk '/Mem:/ {printf "%d", ($2-$7)*100/$2}')

read -r _ u1 n1 s1 i1 w1 _ < /proc/stat
sleep 1
read -r _ u2 n2 s2 i2 w2 _ < /proc/stat

t1=$((u1 + n1 + s1 + i1 + w1))
t2=$((u2 + n2 + s2 + i2 + w2))
total=$((t2 - t1))
idle=$(((i2 + w2) - (i1 + w1)))

if [ "$total" -le 0 ]; then
  cpu=0
else
  cpu=$(((total - idle) * 100 / total))
fi

check Disk "$disk"
check Memory "$mem"
check CPU "$cpu"

if curl -fsS --max-time 5 "$URL" > /dev/null; then
  log "OK app responds on /health"
else
  log "WARNING app not responding"
  STATUS=1
fi

exit "$STATUS"
