#!/usr/bin/env bash
# log_cleanup.sh - compress old logs and delete very old compressed logs
# Usage: ./log_cleanup.sh [--apply] <log_dir> [compress_days] [delete_days]
# Without --apply it only shows what it would do (dry run).
set -euo pipefail

usage() {
  echo "Usage: $0 [--apply] <log_dir> [compress_days] [delete_days]" >&2
  exit 2
}

apply=false
if [[ ${1:-} == "--apply" ]]; then
  apply=true
  shift
fi

dir=${1:-}
compress_days=${2:-7}
delete_days=${3:-30}

[[ -n $dir ]] || usage
[[ -d $dir ]] || { echo "Error: '$dir' is not a directory" >&2; exit 1; }
[[ $compress_days =~ ^[0-9]+$ && $delete_days =~ ^[0-9]+$ ]] || usage

if $apply; then
  echo "Deleting .log.gz files older than $delete_days days:"
  find "$dir" -type f -name '*.log.gz' -mtime +"$delete_days" -print -delete
  echo "Compressing .log files older than $compress_days days:"
  find "$dir" -type f -name '*.log' -mtime +"$compress_days" -print -exec gzip -f {} \;
else
  echo "DRY RUN (nothing changes). Would delete:"
  find "$dir" -type f -name '*.log.gz' -mtime +"$delete_days" -print
  echo "Would compress:"
  find "$dir" -type f -name '*.log' -mtime +"$compress_days" -print
fi
echo "Done."
