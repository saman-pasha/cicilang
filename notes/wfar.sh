#!/bin/sh
# wfar.sh NAME... : waits until one of the named answers has come (far/NAME.txt has more than its `sent' line), prints what came
D=$(cd "$(dirname "$0")" && pwd)/far; n=0
while [ $n -lt 700 ]; do for f in "$@"; do [ -f $D/$f.txt ] && [ ! -f $D/$f.seen ] && [ "$(wc -l < $D/$f.txt)" -gt 1 ] && { touch $D/$f.seen; echo "== $f"; head -c 3500 $D/$f.txt; exit 0; }; done; sleep 10; n=$((n + 1)); done
