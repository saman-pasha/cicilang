#!/bin/sh
# The lists' gate (1.6.196): a program a line, held to clang's own words, exit status and output. GREEN or RED.
#
#   sh test/lists.sh
#   LISTS_ONLY='D|TOPIC' sh test/lists.sh        # the lines alone whose `AREA|TOPIC|MODE|FILE|FLAGS' matches the ERE
#   LISTS_JOBS=2 sh test/lists.sh                # two lines at a time in place of four
#
# A LINE OF A LIST, `TOPIC|MODE|FILE|FLAGS', IS A CHECK (test/c/group196/AREA/LIST): FILE stands beside the list, a .c for
# cicilang and clang, a .cpp for cicilang++ and clang++ over libc++, FLAGS go to both, and the lines of one topic are one line
# of the gate. A file with a line in a list needs no line in the driver gate and no .expect: clang says what is right in the
# gate's own run. The modes:
#   w  -fsyntax-only: the exit status and each error, warning and note, the columns and the snippets left out
#   l  -c: the same, the code generation's words among them
#   n  -fsyntax-only: the exit status and the errors alone, no note and no warning (1.6.295): an ill-formed program of many calls
#   r  the program built and run: its build's words, its output and its exit status
#   k  w twice and then r, over the user's store: the second read is served from it
#   e  the program built and run, held to NAME.expect: what clang cannot build (ccllib, the language's own forms)
#   f  a refusal's exit status and words, held to NAME.expect: what clang takes and cicilang refuses (the safe part)
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/config.sh"
[ -x "$C" ] || { echo "SKIP (no cocolog binary at $C -- set COCOLOG)"; exit 0; }
[ -f "$ROOT/library/cicilang.so" ] || { echo "SKIP (no library/cicilang.so -- sh module/build.sh)"; exit 0; }
[ -f "$ROOT/library/ccl_llvm.so" ] || { echo "SKIP (no library/ccl_llvm.so -- sh module/build-llvm.sh)"; exit 0; }
CLANG=$(command -v clang || command -v "${LLVM:-/usr/lib/llvm-23}/bin/clang"); CLANGXX=$(command -v clang++ || command -v "${LLVM:-/usr/lib/llvm-23}/bin/clang++")
[ -n "$CLANG" ] && [ -n "$CLANGXX" ] || { echo "SKIP (no clang for the references)"; exit 0; }
CC="$ROOT/bin/cicilang"
RUNLIB=""; [ -n "${LLVM:-}" ] && [ -f "$LLVM/lib/libc++.so.1" ] && RUNLIB="-Wl,-rpath,$LLVM/lib -L$LLVM/lib -lc++abi"

# the words of a run as the driver gate's fmtf has them: no column, no snippet, no directory. A substitution a kind: a Mac's
# sed has no \| in a basic expression. A word of a flag begins with the compiler's own name, clang's in both (1.6.218)
words() { grep 'warning:\|error:\|note:' "$1" | sed 's/^\(.*\):\([0-9][0-9]*\):[0-9][0-9]*: warning: /\1:\2: warning: /; s/^\(.*\):\([0-9][0-9]*\):[0-9][0-9]*: error: /\1:\2: error: /; s/^\(.*\):\([0-9][0-9]*\):[0-9][0-9]*: note: /\1:\2: note: /; s/^\(.*\):\([0-9][0-9]*\):[0-9][0-9]*: fatal error: /\1:\2: fatal error: /; s/^[^ ]*\/\([^\/ ]*:[0-9][0-9]*: \)/\1/; s/^\.\///; s/^cicilang\(+*\): /clang\1: /'; }

# ONE RUN UNDER ITS CAPS: the compiler 2800 MB of address space and a time, clang a time alone (it reserves more than it uses)
capped() {   # capped SECS CMD...: past the time its process group is killed, and the status is 124 or 137
  _cs=$1; shift
  if [ -n "$TIMEOUT" ]; then "$TIMEOUT" -s KILL "$_cs" "$@"; else "$@"; fi
}
TIMEOUT=$(command -v timeout || command -v gtimeout || :)
mine() { ( ulimit -v 2867200 2>/dev/null; capped "$@" ); }

# lists.sh --chunk DIR FROM TO: the lines FROM to TO of DIR/lines, one after another; DIR/N.out holds what differs, none where nothing does
one() {   # one N AREADIR MODE FILE FLAGS: 0 and no text where cicilang's run is the reference's
  _n=$1; _d=$2; _m=$3; _f=$4; _fl=$5; _w="$W/$_n"
  [ -f "$_d/$_f" ] || { echo "     no such file: $_d/$_f"; return 1; }
  cd "$_d" || return 1
  case $_f in (*.cpp|*.cc|*.cppm) _me="$CC++"; _ref="$CLANGXX -stdlib=libc++ -Wno-unused-command-line-argument"; _rl=$RUNLIB; _t=400 ;; (*) _me="$CC --no-kb"; _ref=$CLANG; _rl=""; _t=120 ;; esac
  case $_m in (k) _me=${_me% --no-kb} ;; esac
  # shellcheck disable=SC2086
  case $_m in
    (w|l|n) [ "$_m" != l ] && _how=-fsyntax-only || _how="-c -o /dev/null"
      capped 120 $_ref $_fl $_how "$_f" > "$_w.r" 2>&1 < /dev/null; [ $? -eq 0 ] && _s=0 || _s=1; { echo "exit $_s"; words "$_w.r"; } > "$_w.want"
      mine "$_t" $_me $_fl $_how "$_f" > "$_w.m" 2>&1 < /dev/null; _s=$?; { echo "exit $_s"; words "$_w.m"; } > "$_w.got"
      if [ "$_m" = n ]; then for _i in want got; do grep -v ': warning: \|: note: ' "$_w.$_i" > "$_w.n"; mv "$_w.n" "$_w.$_i"; done; fi ;;
    (r|k)
      if [ "$_m" = k ]; then for _i in 1 2; do one "$_n" "$_d" w "$_f" "$_fl" K || return 1; done; _me=${_me% --no-kb}; cd "$_d" || return 1; fi
      built "$_ref" "$_rl" > "$_w.want"; built "$_me" "" > "$_w.got" ;;
    (e) _x=${_f%.*}.expect; [ -f "$_x" ] || { echo "     no $_x"; return 1; }
      cp "$_x" "$_w.want"
      if mine "$_t" $_me $_fl "$_f" -lm -lpthread -o "$_w.x" > "$_w.r" 2>&1 < /dev/null; then capped 60 "$_w.x" > "$_w.got" 2>&1 < /dev/null; _s=$?; [ "$_s" -eq 0 ] || echo "exit $_s" >> "$_w.got"
      else { echo "the build failed"; words "$_w.r"; } > "$_w.got"; fi ;;
    (f) _x=${_f%.*}.expect; [ -f "$_x" ] || { echo "     no $_x"; return 1; }
      { echo "exit 1"; grep . "$_x" | sed 's/^cicilang\(+*\): /clang\1: /'; } > "$_w.want"
      mine "$_t" $_me $_fl -c "$_f" -o "$_w.x" > "$_w.r" 2>&1 < /dev/null; _s=$?; { echo "exit $_s"; words "$_w.r"; } > "$_w.got" ;;
    (*) echo "     no such mode: $_m"; return 1 ;;
  esac
  rm -f "$_w.x"
  cmp -s "$_w.want" "$_w.got" && { rm -f "$_w.want" "$_w.got" "$_w.r" "$_w.m"; return 0; }
  diff "$_w.want" "$_w.got" | grep '^[<>]' | head -8 | cut -c1-240 | sed 's/^/     /'; return 1
}
built() {   # built COMPILER LIBS: the build's words, the output, the status
  # shellcheck disable=SC2086
  if [ "$1" = "$_me" ]; then mine "$_t" $1 $_fl "$_f" -o "$_w.x" > "$_w.r" 2>&1 < /dev/null; else capped 120 $1 $_fl "$_f" -o "$_w.x" $2 > "$_w.r" 2>&1 < /dev/null; fi
  _s=$?; [ "$_s" -eq 0 ] || { echo "the build's exit $_s"; words "$_w.r"; return; }
  words "$_w.r"; capped 20 "$_w.x" 2>&1 < /dev/null; echo "exit $?"; rm -f "$_w.x"
}
if [ "${1:-}" = --chunk ]; then
  W=$2; sed -n "$3,$4p" "$W/lines" | while IFS='	' read -r n d t m f fl; do   # the fields' separator is a tab: a flag may hold a |
    one "$n" "$d" "$m" "$f" "$fl" > "$W/$n.out" 2>&1 && : > "$W/$n.ok" || { [ -s "$W/$n.out" ] || echo "     it failed with no word" > "$W/$n.out"; }
  done
  exit 0
fi

. "$HERE/parlib.sh"
W=$(mktemp -d "${TMPDIR:-/tmp}/cicilang-lists-XXXXXX")
trap 'rm -rf "$W"' EXIT
J=${LISTS_JOBS:-4}
for l in "$ROOT"/test/c/*/*/LIST; do
  [ -f "$l" ] || continue
  d=$(dirname "$l"); a=$(basename "$d")
  grep -v '^#' "$l" | grep . | { if [ -n "${LISTS_ONLY:-}" ]; then sed "s/^/$a|/" | grep -E "$LISTS_ONLY" | sed "s/^$a|//"; else cat; fi; } \
    | awk -v d="$d" 'BEGIN { FS = "|"; OFS = "\t" } { f = $4; for (i = 5; i <= NF; i++) f = f "|" $i; gsub(/^ +| +$/, "", $2); gsub(/^ +| +$/, "", $3); print d, $1, $2, $3, f }'
done | awk '{ print NR "\t" $0 }' > "$W/lines"
N=$(wc -l < "$W/lines" | tr -d ' ')
[ "$N" -gt 0 ] || { echo "SKIP (no line of a list matches)"; exit 0; }
# eight lines a job, so that the pool's one second a launch is no part of the cost worth a word
i=1; while [ "$i" -le "$N" ]; do echo "sh \"$HERE/lists.sh\" --chunk \"$W\" $i $((i + 7))"; i=$((i + 8)); done > "$W/jobs"
ccl_pool "$J" "${LISTS_LAUNCH_MB:-9000}" "${LISTS_HARD_MB:-14000}" < "$W/jobs" || { echo "RED: the pool passed its memory cap"; exit 1; }
# a line a topic, in the lists' order; each line that differs named under it with what differs
bad=0; topics=0; prev=""
awk -F'	' '{ k = $2 "\t" $3; if (!(k in s)) { s[k] = 1; print k } }' "$W/lines" > "$W/topics"
while IFS='	' read -r d t; do
  topics=$((topics + 1)); a=$(basename "$d")
  [ "$a" = "$prev" ] || { echo "-- $(basename "$(dirname "$d")")/$a"; prev=$a; }
  awk -F'	' -v d="$d" -v t="$t" '$2 == d && $3 == t { print $1 "\t" $4 "\t" $5 "\t" $6 }' "$W/lines" > "$W/of"
  n=$(wc -l < "$W/of" | tr -d ' '); b=0
  while IFS='	' read -r i m f fl; do [ -f "$W/$i.ok" ] || b=$((b + 1)); done < "$W/of"
  if [ "$b" -eq 0 ]; then printf 'ok   %s (%s)\n' "$t" "$n"
  else
    printf 'FAIL %s (%s of %s)\n' "$t" "$b" "$n"; bad=$((bad + b))
    while IFS='	' read -r i m f fl; do [ -f "$W/$i.ok" ] || { echo "   $m $f $fl"; cat "$W/$i.out" 2>/dev/null || echo "     it did not run"; }; done < "$W/of"
  fi
done < "$W/topics"
echo
if [ "$bad" -eq 0 ]; then echo "GREEN ($N lines in $topics topics, each as clang has it or as its .expect says)"; else echo "RED ($bad of $N lines)"; exit 1; fi
