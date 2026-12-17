#!/usr/bin/env bash
# server_health.sh - report CPU, memory and disk usage (Linux)
# Usage: ./server_health.sh [threshold_percent]
# Exit codes: 0 = healthy, 1 = above threshold, 2 = bad input
set -euo pipefail

THRESHOLD=${1:-80}
if ! [[ $THRESHOLD =~ ^[0-9]+$ ]]; then
  echo "Error: threshold must be a whole number" >&2
  exit 2
fi

status=0

check() {
  local name=$1 value=$2
  if (( value >= THRESHOLD )); then
    echo "$name: ${value}%  [WARNING]"
    status=1
  else
    echo "$name: ${value}%  [OK]"
  fi
}

# CPU: compare two readings of /proc/stat, one second apart
read_cpu() {
  awk '/^cpu /{idle=$5+$6; total=0; for(i=2;i<=9;i++) total+=$i; print idle, total}' /proc/stat
}
read -r idle1 total1 <<< "$(read_cpu)"
sleep 1
read -r idle2 total2 <<< "$(read_cpu)"
dt=$(( total2 - total1 ))
cpu=$(( dt > 0 ? 100 * (dt - (idle2 - idle1)) / dt : 0 ))

mem=$(awk '/^MemTotal/{t=$2} /^MemAvailable/{a=$2} END{printf "%d", (t-a)*100/t}' /proc/meminfo)
disk=$(df -P / | awk 'NR==2{gsub("%",""); print $5}')

echo "Health report: $(hostname) - $(date '+%F %T')"
check "CPU" "$cpu"
check "Memory" "$mem"
check "Disk (/)" "$disk"
exit "$status"
