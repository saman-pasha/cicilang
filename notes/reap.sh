#!/bin/sh
# reap.sh: each half minute, the cold header reads whose build is gone (ppid 1), compiles that run past half an hour, and compiles whose directory is gone, are stopped
while :; do
  ps -eo pid=,ppid=,etimes=,args= | awk '$2 == 1 && /cocolog --local query .*ccl_drive_header\(/ { print $1 } $3 > 1800 && /cocolog --local query .*ccl_drive\(/ && !/awk/ { print $1 }' > /dev/shm/reap.l
  for p in $(pgrep -f 'cocolog --local query'); do case $(readlink /proc/$p/cwd 2>/dev/null) in *' (deleted)') echo "$p" ;; esac; done >> /dev/shm/reap.l
  while read -r p; do echo "$(date -u +%H:%M) $p $(ps -o etimes=,args= -p "$p" | cut -c1-180)"; kill -9 "$p" 2>/dev/null; done < /dev/shm/reap.l
  sleep 30
done
