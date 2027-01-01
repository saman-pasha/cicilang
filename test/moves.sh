#!/bin/sh
# moves.sh -- A RECORD IS MOVED BY ITS BYTES, AS CLANG MOVES IT (1.6.196): each function of moves4.c, the copies and the fills that its IR
# writes -- the alignments, the size and the volatile mark of each llvm.memcpy and llvm.memset --, by cicilang and by clang on three
# targets, and no whole load or store of a record past sixteen bytes left in cicilang's. An alignment past eight is `+' where the two
# are held to each other, since clang knows more of some places (a member of an object aligned at 32), and cicilang's is never past clang's.
#
#   sh test/moves.sh                     the gate (1.6.218): this checkout on the three targets, GREEN or RED
#   sh test/moves.sh ROOT [TARGET ...]        a line a target, `TARGET ok' or `TARGET BAD ...' with the first functions that differ
# or from a gate, a file of functions: . moves.sh; MOVES_ROOT=$ROOT MOVES_DIR=$D moves_said [TARGET ...]
moves_form() { awk '
  /^define / { f = $0; sub(/\(.*/, "", f); sub(/.*@/, "", f); next }
  /^}/ { f = "" }
  f != "" && /call void @llvm\.mem(cpy|set)\./ {
    k = /memcpy/ ? "copy" : "zero"; n = split($0, a, "ptr "); al = ""
    for (i = 2; i <= n; i++) if (match(a[i], /align [0-9]+ [%@]/)) al = al " " substr(a[i], RSTART + 6, RLENGTH - 8); else if (a[i] ~ /^[%@]/) al = al " 1"
    if (CAP) { m = split(al, b, " "); al = ""; for (i = 1; i <= m; i++) al = al " " (b[i] + 0 > 8 ? "+" : b[i] == 8 ? "+" : b[i]) }
    match($0, /i64 [0-9]+, i1 [a-z]+/); s = substr($0, RSTART, RLENGTH); sub(/i64 /, "", s); sub(/, i1/, "", s); if (!seen[f " " k al " " s]++) print f, k al, s }
  f != "" && WHOLE && (/= load (volatile )?%(struct|union)\./ || /store (volatile )?%(struct|union)\./ || /store \[/) { if ($0 !~ /%struct\.Small/) print f, "whole" }' WHOLE="$2" CAP="$3" "$1" | sort; }
# ... the functions whose alignments in the first form pass the second's, place by place
moves_past() { paste -d' ' "$1" "$2" | awk 'NF % 2 == 0 && $1 == $(NF / 2 + 1) { h = NF / 2; for (i = 3; i <= h - 2; i++) if ($i + 0 > $(i + h) + 0) print $1, $i, "past", $(i + h) }'; }
moves_said() { : "${MOVES_ROOT:?}" "${MOVES_DIR:?}"; [ $# -gt 0 ] || set -- x86_64-linux-gnu aarch64-linux-gnu arm64-apple-macos
  _mv_f=$MOVES_ROOT/test/c/group196/P/moves4.c
  for _mv_t; do
    ( cd "$MOVES_DIR" && ulimit -v 2867200 2>/dev/null; "$MOVES_ROOT/bin/cicilang" --no-kb "--target=$_mv_t" -w -S -emit-llvm "$_mv_f" -o mine.ll < /dev/null > mine.said 2>&1 || echo "exit $?" >> mine.said )
    ( cd "$MOVES_DIR" && ${CLANG:-clang} "--target=$_mv_t" -w -S -emit-llvm "$_mv_f" -o clang.ll < /dev/null > clang.said 2>&1 )
    moves_form "$MOVES_DIR/mine.ll" 1 1 2>/dev/null | grep -v '^cond_' > "$MOVES_DIR/mine.form"; moves_form "$MOVES_DIR/clang.ll" "" 1 | grep -v '^small \|^cond_' > "$MOVES_DIR/clang.form"
    moves_form "$MOVES_DIR/mine.ll" 1 "" > "$MOVES_DIR/mine.al.all" 2>/dev/null; grep -v '^cond_' "$MOVES_DIR/mine.al.all" > "$MOVES_DIR/mine.al"; moves_form "$MOVES_DIR/clang.ll" "" "" | grep -v '^small \|^cond_' > "$MOVES_DIR/clang.al"
    grep '^cond_' "$MOVES_DIR/mine.al.all" > "$MOVES_DIR/mine.own"; sed -n '/^.. two arms, one copy: /p' "$_mv_f" | sed 's/^.*where one is\. //; s/ \*\/$//' | tr ';' '\n' | sed 's/^ *own: //' > "$MOVES_DIR/own"   # a conditional's one copy, the file's own words
    if [ -s "$MOVES_DIR/mine.said" ]; then echo "$_mv_t BAD: $(head -1 "$MOVES_DIR/mine.said")"
    elif [ -n "$(moves_past "$MOVES_DIR/mine.al" "$MOVES_DIR/clang.al")" ]; then echo "$_mv_t BAD: $(moves_past "$MOVES_DIR/mine.al" "$MOVES_DIR/clang.al" | head -4 | tr '\n' ';')"
    elif [ -s "$MOVES_DIR/clang.form" ] && cmp -s "$MOVES_DIR/mine.form" "$MOVES_DIR/clang.form" && cmp -s "$MOVES_DIR/mine.own" "$MOVES_DIR/own"; then echo "$_mv_t ok"
    elif ! cmp -s "$MOVES_DIR/mine.own" "$MOVES_DIR/own"; then echo "$_mv_t BAD: $(diff "$MOVES_DIR/mine.own" "$MOVES_DIR/own" | grep '^[<>]' | tr '\n' ';')"
    else echo "$_mv_t BAD: $(diff "$MOVES_DIR/mine.form" "$MOVES_DIR/clang.form" | grep '^[<>]' | head -4 | tr '\n' ';')"; fi
  done; }
case ${0##*/} in moves.sh)
  if [ $# -eq 0 ]; then
    HERE=$(cd "$(dirname "$0")" && pwd); . "$HERE/config.sh"
    [ -x "$C" ] || { echo "SKIP (no cocolog binary at $C -- set COCOLOG)"; exit 0; }
    [ -f "$ROOT/library/cicilang.so" ] || { echo "SKIP (no library/cicilang.so -- sh module/build.sh)"; exit 0; }
    CLANG=$(command -v clang || command -v "${LLVM:-/usr/lib/llvm-23}/bin/clang"); [ -n "$CLANG" ] || { echo "SKIP (no clang for the reference)"; exit 0; }; export CLANG
    if sh "$HERE/moves.sh" "$ROOT"; then echo "GREEN: moves"; exit 0; else echo "RED: a record's copies are not clang's"; exit 1; fi
  fi
  MOVES_ROOT=$(cd "$1" && pwd) || exit 2; shift; MOVES_DIR=$(mktemp -d "${TMPDIR:-/tmp}/cicilang-moves-XXXXXX") || exit 2; trap 'rm -rf "$MOVES_DIR"' EXIT
  moves_said "$@" > "$MOVES_DIR/said"; cat "$MOVES_DIR/said"; ! grep -q ' BAD' "$MOVES_DIR/said" ;;
esac
