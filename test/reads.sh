#!/bin/sh
# How each header of a file was read (1.6.166): sh test/reads.sh FILE [FLAGS...] -- one line an #include, a header inside a
# header under it: its path, its read (raw, preprocessed, a summary, unreadable), whole or partial, and what it declares.
# FLAGS are the level's and the language's alone: -std=c23, -x c++. Run over a fresh HOME, so that no kept read is served.
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/config.sh"
[ $# -ge 1 ] || { echo "usage: sh test/reads.sh FILE [-std=LEVEL]"; exit 2; }
f=$1; shift
D=$(mktemp -d "${TMPDIR:-/tmp}/cicilang-reads-XXXXXX")
trap 'rm -rf "$D"' EXIT
std=""; for a in "$@"; do case $a in (-std=c++*) std="nb_setval('\$ccl_std', ${a#-std=c++}), " ;; (-std=c*|-std=gnu*) lv=${a#-std=}; lv=${lv#gnu}; lv=${lv#c}; std="nb_setval('\$ccl_c_std', $lv), " ;; esac; done
HOME="$D" CCL_READS_FILE="$f" "$C" --local query "ensure_loaded('$ROOT/test/reads.pl'), ${std}rd_main" 2>&1 < /dev/null | grep -av "^Warning\|^true\|^false\|^$\|^  *[0-9][0-9]*\. \|answer(s)\.$"
