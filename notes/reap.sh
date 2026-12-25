#!/bin/sh
# reap.sh: each half minute, the cold header reads whose build is gone (ppid 1), and compiles that run past an hour, are stopped
while :; do
  ps -eo pid=,ppid=,etimes=,args= | awk '$2 == 1 && /cocolog --local query .*ccl_drive_header\(/ { print $1 } $3 > 3600 && /cocolog --local query .*ccl_drive\(/ && !/awk/ { print $1 }' | while read -r p; do echo "$(date -u +%H:%M) $p $(ps -o etimes=,args= -p "$p" | cut -c1-180)"; kill -9 "$p" 2>/dev/null; done
  sleep 30
done
