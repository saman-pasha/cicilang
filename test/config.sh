# Sourced by every gate: where the neighbours are, and this checkout's
# library/ at the FRONT of COCOLOG_LIBRARY, whatever the caller had behind
# it -- the way cocolog's own test/library-path.sh does.
ROOT=$(cd "$(dirname "$0")/.." && pwd)
CICILI=${CICILI:-$HOME/Projects/GitHub/cicili}
COCOLOG=${COCOLOG:-$HOME/Projects/GitHub/cocolog}
C="$COCOLOG/cocolog"
COCOLOG_LIBRARY="$ROOT/library${COCOLOG_LIBRARY:+:$COCOLOG_LIBRARY}"
export COCOLOG_LIBRARY CICILI COCOLOG
# every gate builds uncached: a C++ build's IR cache (~/.cicilang/cpp/ir, 0.221) is the user's, and a gate's builds are its
# fixtures' own (the driver gate's own check of the cache unsets it for its two builds)
CICILANG_NO_IR_CACHE=1
export CICILANG_NO_IR_CACHE

# the knowledge base every gate uses: the user's, ~/.cicilang/KB, so the system
# headers are read once, the first run being the initialization phase, and
# served as static data to every later run (owner's rule); a gate that wants
# a fresh one sets CICILANG_KB itself
export CICILANG_KB="${CICILANG_KB:-$HOME/.cicilang/KB}"
# stamped with the reader's grammar version and started afresh when it
# changes, as bin/cicilang does (its kb_prepare is this one's twin): cocolog's
# store never reclaims a retracted row, and a fat store slows every
# predicate's first call
ccl_kb_prepare() {
  v=$(awk '/^ccl_reader_version\(/ { sub(/^ccl_reader_version\(/, ""); sub(/\).*/, ""); r = $0 } /^ccl_lowering_version\(/ { sub(/^ccl_lowering_version\(/, ""); sub(/\).*/, ""); l = $0 } END { print r "." l }' "$ROOT/library/ccl_syntax.pl" "$ROOT/library/ccl_ir.pl")
  stamp="$1.version"; have=""
  [ -f "$stamp" ] && read -r have < "$stamp"
  if [ -f "$1/data.bin" ] && [ "$have" != "$v" ]; then rm -rf "$1"; have=""; fi
  [ -d "$1" ] || mkdir -p "$1"
  [ "$have" = "$v" ] || echo "$v" > "$stamp"
  # vacuumed before each gate (0.128): a gate's numbers measure the change, never the store's history
  [ -f "$1/data.bin" ] && [ -x "$COCOLOG/cocolog" ] && "$COCOLOG/cocolog" --embed "$1" vacuum > /dev/null 2>&1 < /dev/null
  :
}
# ON A MAC THE SDK IS THE ONE THAT clang READS (1.6.170): the compiler finds an SDK by $SDKROOT, then at the Command Line Tools'
# and Xcode's places, and clang by xcrun's; where the two differ, a note in a header names another path -- the mac job's notes of
# Apple's <secure/_string.h> did. The gates give both the one that xcrun names
if [ "$(uname -s)" = Darwin ] && [ -z "${SDKROOT:-}" ]; then _sdk=$(xcrun --show-sdk-path 2>/dev/null) && [ -d "$_sdk" ] && SDKROOT=$_sdk && export SDKROOT; :; fi
ccl_kb_prepare "$CICILANG_KB"
