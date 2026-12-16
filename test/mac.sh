#!/bin/sh
# test/mac.sh -- THE MAC'S GATE (1.6.158; the owner's rule: "For Mac tests use github CI specific for these tests"): what a
# Mac alone proves, run natively by the CI's mac job on Apple silicon (.github/workflows/gates.yml, `test/ci.sh mac'), a
# machine of 7 GB that holds no C++ gate. C++ ON THIS MAC: the fixtures of test/cpp/abi.list, which the cross gate builds
# for aarch64 Linux, each built by cicilang++ and by the tree's clang++ ($LLVM/bin/clang++ over the SDK and the libc++
# that cicilang++ reads), both run here and compared; a fixture in the language's own forms, which clang++ does not read,
# is held to its .expect. THEN THE C++ ABI ON THIS MAC: each pair of test/cpp/link, its helper built by clang++ and its
# main by cicilang++, linked and run beside clang++'s build of both units -- each value of each line the same. Each build
# under the caps of the cross gate (ccl_xcapped, parlib.sh). A SKIP off a Mac, where the cross gate and the C++ gate hold
# the same forms; MAC_ON_ANY=1 runs it on any box, a probe of the gate itself. THEN THE C LIBRARY OF THIS MAC (1.6.160): each
# header of the SDK read by cicilang and by clang, and the macros that -E -dM lists. GREEN or RED.
#
#   sh test/mac.sh
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/config.sh"
[ "$(uname -s)" = Darwin ] || [ "${MAC_ON_ANY:-0}" = 1 ] || { echo "SKIP (no Mac: this gate runs on macOS, in the CI's mac job; MAC_ON_ANY=1 runs it here)"; exit 0; }
[ -x "$C" ] || { echo "SKIP (no cocolog binary at $C -- set COCOLOG)"; exit 0; }
[ -f "$ROOT/library/cicilang.so" ] || { echo "SKIP (no library/cicilang.so -- sh module/build.sh)"; exit 0; }
[ -f "$ROOT/library/ccl_llvm.so" ] || { echo "SKIP (no library/ccl_llvm.so -- sh module/build-llvm.sh)"; exit 0; }
CLANGXX=$(command -v "${LLVM:-/nonexistent}/bin/clang++" || command -v clang++)
[ -n "$CLANGXX" ] || { echo "SKIP (no clang++ for the references)"; exit 0; }
SDK=""; [ "$(uname -s)" = Darwin ] && SDK=$(xcrun --show-sdk-path 2>/dev/null) && [ -d "$SDK" ] || SDK=""
REF="$CLANGXX ${SDK:+-isysroot $SDK} -stdlib=libc++ -w"
CXX="$ROOT/bin/cicilang++"; LK="$ROOT/test/cpp/link"
D=$(mktemp -d "${TMPDIR:-/tmp}/cicilang-mac-XXXXXX")
trap 'rm -rf "$D"' EXIT
. "$HERE/parlib.sh"
XSECS=${MAC_SECS:-1800}; XMB=${MAC_MB:-2800}   # each build's caps: the first fixtures read the headers cold
failures=0
echo "-- C++ on this machine, $(uname -s) on $(uname -m): test/cpp/abi.list, each fixture built by cicilang++ and by $CLANGXX over its libc++, run and compared"
for src in $(sed -e 's/#.*//' -e '/^ *$/d' -e "s|^|$ROOT/test/cpp/|" "$ROOT/test/cpp/abi.list"); do
  n=$(basename "$src" .cpp); dir=$(dirname "$src"); fl=""; [ -f "$dir/$n.flags" ] && fl=$(cat "$dir/$n.flags")
  inp="$dir/$n.stdin"; [ -f "$inp" ] || inp=/dev/null
  # shellcheck disable=SC2086
  ( cd "$dir" && ccl_xcapped "$CXX" $fl "$src" -o "$D/$n" ) > "$D/$n.log" 2>&1 < /dev/null
  # shellcheck disable=SC2086
  if ( cd "$dir" && $REF $fl "$src" -o "$D/$n.ref" > "$D/$n.rlog" 2>&1 ); then
    ( cd "$dir" && "$D/$n.ref" > "$D/$n.want" 2>&1 < "$inp"; echo "exit $?" >> "$D/$n.want" ); how=clang++
  elif [ -f "$dir/$n.expect" ]; then cp "$dir/$n.expect" "$D/$n.want"; how=expect
  else printf 'FAIL C++ %-14s clang++ built no reference: %s\n' "$n" "$(head -1 "$D/$n.rlog" | cut -c1-120)"; failures=$((failures + 1)); continue; fi
  if [ ! -x "$D/$n" ]; then printf 'FAIL C++ %-14s %s\n' "$n" "$(grep -a 'error' "$D/$n.log" | head -1 | cut -c1-140)"; grep -a -E 'error|note' "$D/$n.log" | sed -n '2,9p' | cut -c1-200 | sed 's/^/     /'; failures=$((failures + 1)); continue; fi
  ( cd "$dir" && timeout -s KILL 300 "$D/$n" > "$D/$n.got" 2>&1 < "$inp"; echo "exit $?" >> "$D/$n.got" )
  if cmp -s "$D/$n.got" "$D/$n.want"; then printf 'ok   C++ %-14s %-7s %s\n' "$n" "$how" "$(tail -1 "$D/$n.got")"
  else printf 'FAIL C++ %-14s output differs from %s\n' "$n" "$how"; diff "$D/$n.want" "$D/$n.got" | head -6 | sed 's/^/     /'; failures=$((failures + 1)); fi
done
echo "-- the C++ ABI on this machine: each pair of test/cpp/link, its helper by clang++ and its main by cicilang++, beside clang++'s build of both"
pair() {   # pair NAME WHAT [FLAG]: NAME_helper.cpp by clang++, NAME_main.cpp by cicilang++, linked and run; FLAG (-O2) for both compilers
  _pn=$1; _pw=$2; _pf=${3:-}
  # shellcheck disable=SC2086
  if ! ( cd "$D" && $REF -std=c++17 $_pf -c "$LK/${_pn}_helper.cpp" -o "p_$_pn.o" && $REF -std=c++17 $_pf "$LK/${_pn}_main.cpp" "$LK/${_pn}_helper.cpp" -o "p_$_pn.ref" \
         && timeout -s KILL 300 "./p_$_pn.ref" > "p_$_pn.want" 2>&1 ) > "$D/p_$_pn.rlog" 2>&1; then
    printf 'FAIL %s: clang++ built no reference: %s\n' "$_pw" "$(head -1 "$D/p_$_pn.rlog" | cut -c1-120)"; failures=$((failures + 1)); return
  fi
  # shellcheck disable=SC2086
  ( cd "$D" && ccl_xcapped "$CXX" $_pf "$LK/${_pn}_main.cpp" "p_$_pn.o" -o "p_$_pn" ) > "$D/p_$_pn.log" 2>&1 < /dev/null
  if [ ! -x "$D/p_$_pn" ]; then printf 'FAIL %s: %s\n' "$_pw" "$(grep -a 'error' "$D/p_$_pn.log" | head -1 | cut -c1-140)"; grep -a -E 'error|note' "$D/p_$_pn.log" | sed -n '2,9p' | cut -c1-200 | sed 's/^/     /'; failures=$((failures + 1)); return; fi
  ( cd "$D" && timeout -s KILL 300 "./p_$_pn" > "p_$_pn.got" 2>&1 )
  if [ -s "$D/p_$_pn.want" ] && cmp -s "$D/p_$_pn.got" "$D/p_$_pn.want"; then printf 'ok   %s: %s\n' "$_pw" "$(tr '\n' ' ' < "$D/p_$_pn.got" | cut -c1-100)"
  else printf 'FAIL %s\n' "$_pw"; diff "$D/p_$_pn.want" "$D/p_$_pn.got" | head -6 | sed 's/^/     /'; failures=$((failures + 1)); fi
}
pair abi "classes cross a call to clang++'s code as the Itanium ABI lays them (0.161)"
pair memptr "pointers to member functions both ways (0.161)"
pair byval "a by-value parameter of a class with a destructor both ways, destroyed once by the caller (0.207)"
pair names "the program's own functions by their Itanium names both ways (1.6.140, 1.6.146)"
pair specials "constructors, destructors, operators and conversion functions by their Itanium names (1.6.147)"
pair insts "templates' explicit instances, friends, allocation functions, static data members and a namespace's objects (1.6.148)" -O2
pair tables "the tables by the key function, a template's instance's, and the functions over its instances (1.6.149)" -O2
pair statics "a static member function's address, its Itanium symbol in both units (1.6.150)"
pair vtts "the base variants and the VTTs of each compiler read by the other (1.6.151)"
pair thunks "the tables reach one another's overrides through the thunks' Itanium names (1.6.151)"
pair covthunks "covariant overrides through the _ZTc thunks (1.6.152)"
pair odr "a header's inline functions' static locals and closures, one in the program (1.6.155)" -O2
# THE C LIBRARY OF THIS MAC (1.6.160): each header of the SDK that clang reads, read by cicilang -fsyntax-only, then the
# macros that -E -dM lists at the end of an empty file -- the predefined ones -- and at the end of a file of every header
# that both read, held to clang's, each line that differs shown. The mac job of 1.6.158 found the C gates' reads of Apple's
# headers apart from clang's: <stdlib.h> read in part, the fortify macros not made, intmax_t and sprintf's deprecation
CLANG=$(command -v "${LLVM:-/nonexistent}/bin/clang" || command -v clang); CC="$ROOT/bin/cicilang"
echo "-- the C library of this machine: each header that $CLANG reads, read by cicilang; the macros of -E -dM"
HDRS="assert.h complex.h ctype.h errno.h fenv.h float.h inttypes.h iso646.h limits.h locale.h math.h setjmp.h signal.h
 stdalign.h stdarg.h stdatomic.h stdbool.h stddef.h stdint.h stdio.h stdlib.h stdnoreturn.h string.h tgmath.h time.h
 uchar.h wchar.h wctype.h aio.h arpa/inet.h cpio.h dirent.h dlfcn.h err.h execinfo.h fcntl.h fnmatch.h getopt.h glob.h
 grp.h iconv.h langinfo.h libgen.h monetary.h net/if.h netdb.h netinet/in.h netinet/tcp.h nl_types.h poll.h pthread.h
 pwd.h regex.h sched.h search.h semaphore.h spawn.h strings.h sys/ipc.h sys/mman.h sys/resource.h sys/select.h
 sys/socket.h sys/stat.h sys/statvfs.h sys/time.h sys/times.h sys/types.h sys/uio.h sys/un.h sys/utsname.h sys/wait.h
 syslog.h tar.h termios.h unistd.h utime.h utmpx.h wordexp.h"
: > "$D/all.c"; hn=0; hok=0
for h in $HDRS; do
  printf '#include <%s>\nint main(void) { return 0; }\n' "$h" > "$D/h.c"
  "$CLANG" -fsyntax-only -w "$D/h.c" > /dev/null 2>&1 || { echo "skip  <$h>: clang reads it not here"; continue; }
  hn=$((hn + 1))
  ( cd "$D" && ccl_xcapped "$CC" -fsyntax-only h.c ) > "$D/h.log" 2>&1 < /dev/null
  if [ $? -eq 0 ] && ! grep -a -q 'error' "$D/h.log"; then hok=$((hok + 1)); printf '#include <%s>\n' "$h" >> "$D/all.c"
  else printf 'FAIL C <%s>: %s\n' "$h" "$(grep -a 'error' "$D/h.log" | head -1 | cut -c1-160)"; grep -a -E 'error|note' "$D/h.log" | sed -n '2,4p' | cut -c1-160 | sed 's/^/     /'; failures=$((failures + 1)); fi
done
echo "     $hok of $hn headers read"
# A MACRO THAT A FREESTANDING HEADER DEFINES IS LEFT OUT of the headers' comparison: the compiler's own (library/include/) and
# clang's resource headers are two texts of one standard, their guards and helpers apart by design (CLAUDE.md); what stays
# is the C library's, which the same predefined macros must make the same. The two version strings are each compiler's own
dm_own() { { cat "$ROOT/library/include/"*.h "$("$CLANG" -print-resource-dir)/include/"*.h; } 2>/dev/null |
  sed -n 's/^[ \t]*#[ \t]*define[ \t][ \t]*\([A-Za-z_][A-Za-z0-9_]*\).*/\1/p' | LC_ALL=C sort -u > "$D/own.names"; }
dm_keep() { if [ "$1" = own ]; then awk 'NR == FNR { n[$1] = 1; next } { s = $2; sub(/\(.*/, "", s); if (!(s in n)) print }' "$D/own.names" -; else cat; fi; }
dm() {   # dm NAME FILE WHAT [own]: the lines of -E -dM that cicilang's and clang's differ in, each shown
  "$CLANG" -E -dM "$D/$2" 2>/dev/null | grep -v '^#define __VERSION__ \|^#define __clang_version__ ' | dm_keep "$4" | LC_ALL=C sort > "$D/$1.want"
  ( cd "$D" && ccl_xcapped "$CC" -E -dM "$2" ) 2>&1 < /dev/null | grep -v '^#define __VERSION__ \|^#define __clang_version__ ' | dm_keep "$4" | LC_ALL=C sort > "$D/$1.got"
  if cmp -s "$D/$1.got" "$D/$1.want"; then echo "ok   -E -dM: $3: $(wc -l < "$D/$1.want" | tr -d ' ') macros, clang's"
  else printf 'FAIL -E -dM: %s: %s lines differ (- clang only, + cicilang only)\n' "$3" "$(LC_ALL=C comm -3 "$D/$1.want" "$D/$1.got" | wc -l | tr -d ' ')"
    LC_ALL=C comm -3 "$D/$1.want" "$D/$1.got" | sed -e 's/^\t/+ /' -e 's/^\([^+]\)/- \1/' | head -${MAC_DM_LINES:-80} | cut -c1-200 | sed 's/^/     /'; failures=$((failures + 1)); fi
}
: > "$D/empty.c"
dm pre empty.c "the predefined macros, the version strings apart"
printf 'int main(void) { return 0; }\n' >> "$D/all.c"
dm_own; dm hdrs all.c "the macros of the $hok headers, the freestanding headers' apart" own
if [ "$failures" -eq 0 ]; then echo "GREEN: mac"; else echo "RED: $failures failure(s)"; exit 1; fi
