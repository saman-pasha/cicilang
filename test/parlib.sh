# test/parlib.sh -- a memory-gated parallel job pool, sourced by the gates.
# A build holds hundreds of megabytes and a header's cold read more (cocolog
# collects its heap since 1.8.36, but what stays live is that large), so N builds
# at once can exhaust the box (RULES.md's findings). The pool runs up to NMAX
# jobs concurrently but launches a new one only while the summed resident size
# of every cocolog process is under LAUNCH_MB, and kills the whole pool if that
# sum ever passes HARD_MB (a RED, as the watchdog is) -- so light builds pack
# onto the cores and a heavy one holds the next launch back until it is done.
# POSIX: the running children are tracked by PID (dash has no `jobs -r').
#
#   ccl_cocolog_rss           -> summed RSS of every cocolog query or run, in MB (a run: the probes and replays
#                                that library(flow/debug) starts under CPP_WHY=1, in process groups of their own; 0.148)
#   ccl_pool NMAX LAUNCH_MB HARD_MB < jobfile   (one shell command a line)

ccl_cocolog_rss() { ps -eo rss,args 2>/dev/null | awk '/[c]ocolog .*(query|run )/ { s += $1 } END { print int(s / 1024) }'; }

# ONE BUILD UNDER A TIME CAP AND A MEMORY CAP (0.161, here since 1.6.158, where the Mac's gate took them beside the cross
# gate): ccl_xcapped CMD... runs CMD under XSECS seconds and XMB megabytes of every cocolog on the box (ccl_cocolog_rss);
# past either its tree is killed, a line says which, and the status is 124
ccl_xkill() { for _xc in $(pgrep -P "$1" 2>/dev/null); do ccl_xkill "$_xc"; done; kill -9 "$1" 2>/dev/null; }
ccl_xcapped() {   # ccl_xcapped CMD...: one build under the time cap XSECS and the memory cap XMB; past either its tree is killed, a line says which, and the status is 124
  "$@" & _xp=$!; _xt=0; _xr=0
  while kill -0 "$_xp" 2>/dev/null; do
    sleep 1; _xt=$((_xt + 1))
    if [ "$_xt" -ge "$XSECS" ]; then ccl_xkill "$_xp"; echo "error: TIMEOUT after ${XSECS} s"; _xr=124; break; fi
    if [ "$(ccl_cocolog_rss)" -gt "$XMB" ]; then ccl_xkill "$_xp"; echo "error: KILLED past ${XMB} MB"; _xr=124; break; fi
  done
  wait "$_xp" 2>/dev/null; _xw=$?; [ "$_xr" -ne 0 ] && return "$_xr"; return "$_xw"
}

ccl_pool_alive() {   # keep only still-running PIDs in $_pids, set _running to the count
  _live=""; _running=0
  for _p in $_pids; do
    if kill -0 "$_p" 2>/dev/null; then _live="$_live $_p"; _running=$((_running + 1)); fi
  done
  _pids=$_live
}

ccl_pool() {
  _nmax=$1; _launch=$2; _hard=$3; _pids=""; _killed=0
  while IFS= read -r _job || [ -n "$_job" ]; do
    _waited=0
    while :; do
      ccl_pool_alive
      _rss=$(ccl_cocolog_rss)
      if [ "$_rss" -gt "$_hard" ]; then
        echo "POOL: summed cocolog RSS ${_rss} MB over hard cap ${_hard} -- killing the pool" >&2
        pkill -9 -f "[c]ocolog .*(query|run )" 2>/dev/null; _killed=1; break
      fi
      if [ "$_running" -lt "$_nmax" ] && [ "$_rss" -lt "$_launch" ]; then break; fi
      sleep 1; _waited=$((_waited + 1))
      [ $((_waited % 600)) -eq 0 ] && ccl_pool_said "the next job has waited $((_waited / 60)) min"
    done
    [ "$_killed" -eq 1 ] && break
    eval "$_job" < /dev/null & _pids="$_pids $!"   # NO JOB READS THE POOL'S INPUT (0.106): that input IS the job list, and cocolog's query loop reads its stdin -- a build swallowed the lines queued behind it, and stdoptionalref ran never
  done
  _waited=0   # the end waits for every job; past ten minutes it says so, every ten
  while ccl_pool_alive; [ "$_running" -gt 0 ]; do sleep 1; _waited=$((_waited + 1)); [ $((_waited % 600)) -eq 0 ] && ccl_pool_said "the pool's end has waited $((_waited / 60)) min"; done
  for _p in $_pids; do wait "$_p" 2>/dev/null; done
  return $_killed
}
# A POOL THAT WAITS LONG SAYS WHY (0.249), on its standard error every ten minutes of one wait: the jobs running, the summed
# RSS against the launch cap, and the cocolog processes, the largest first -- the CI's C++ job on the Intel Mac waited four
# hours and forty minutes in silence, and its log could not tell a job that never ended from memory that never came back
ccl_pool_said() {
  echo "POOL: $1: $_running of $_nmax jobs running, cocolog's RSS $(ccl_cocolog_rss) MB (a launch below $_launch)" >&2
  ps -eo pid,rss,etime,args 2>/dev/null | awk '/[c]ocolog .*(query|run )/' | sort -k2,2nr | head -5 | cut -c1-200 | sed 's/^/POOL:   /' >&2
}

# LONGEST FIRST (LPT): a pool's wall clock is its last job's end, so the heaviest jobs go first
# and the light ones fill the lanes around them. Each job's seconds are recorded in a timings
# file (`KEY SECONDS' a line, appended by the job, the last line per key wins); the next run
# orders its keys by them, the unknown ones first (a new fixture may be the heaviest).
#   ccl_time_record FILE KEY SECS
#   ccl_lpt_order FILE < lines  -> the lines, heaviest first; a line is `KEY [anything]', keyed by its first word
ccl_time_record() { mkdir -p "$(dirname "$1")" 2>/dev/null; echo "$2 $3" >> "$1"; }
ccl_lpt_order() {
  _tf=$1
  awk -v tf="$_tf" 'BEGIN { while ((getline l < tf) > 0) { split(l, a, " "); t[a[1]] = a[2] } }
       { k = $1; if (k in t) print t[k], $0; else print 999999, $0 }' | sort -s -k1,1nr | sed 's/^[^ ]* //'
}
