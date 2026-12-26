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
# WHAT A FAILURE ON THE MAC NEEDS TO BE REPRODUCED ON A BOX WITH NO MAC (1.6.161): with MAC_KEEP, the CI's logs, a C++ fixture
# whose build failed is kept as clang++'s preprocessed text, its words apart (1.6.163), cicilang++'s IR and the build's every
# line (keep/), so that the
# text is built there for an Apple target; it is no check, and the gate's verdict is the same with it or without it
keep_cpp() {   # keep_cpp NAME DIR SRC FLAGS
  [ -n "${MAC_KEEP:-}" ] && [ -d "$MAC_KEEP" ] || return 0
  mkdir -p "$MAC_KEEP/keep"; cp "$D/$1.log" "$MAC_KEEP/keep/$1.build"
  # shellcheck disable=SC2086
  ( cd "$2" && $REF $4 -E "$3" > "$MAC_KEEP/keep/$1.clang.ii" 2> "$MAC_KEEP/keep/$1.clang.err"; ccl_xcapped "$CXX" $4 -S -emit-llvm "$3" -o "$MAC_KEEP/keep/$1.ll" ) > /dev/null 2>&1 < /dev/null
  echo "     kept: keep/$1.build, keep/$1.clang.ii and its words apart, keep/$1.ll"
}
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
  if [ ! -x "$D/$n" ]; then printf 'FAIL C++ %-14s %s\n' "$n" "$(grep -a 'error' "$D/$n.log" | head -1 | cut -c1-140)"; grep -a -E 'error|note' "$D/$n.log" | sed -n '2,9p' | cut -c1-200 | sed 's/^/     /'; failures=$((failures + 1)); keep_cpp "$n" "$dir" "$src" "$fl"; continue; fi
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
  else printf 'FAIL %s\n' "$_pw"; diff "$D/p_$_pn.want" "$D/p_$_pn.got" | head -6 | sed 's/^/     /'; failures=$((failures + 1)); keep_pair "$_pn" "$_pf"; fi
}
# ... AND A PAIR THAT FAILED (1.6.176): the main unit's IR at the pair's flags, both objects' and the program's symbols with their
# sections and weakness, and the program's backtrace under lldb, where it stops -- the tables pair of 1.6.149 stopped at a free
# on the job over 1.6.174, a crash report naming main alone
keep_pair() {   # keep_pair NAME FLAG
  [ -n "${MAC_KEEP:-}" ] && [ -d "$MAC_KEEP" ] || return 0
  mkdir -p "$MAC_KEEP/keep"; _kp=$MAC_KEEP/keep/pair_$1
  # shellcheck disable=SC2086
  ( cd "$D" && ccl_xcapped "$CXX" $2 -S -emit-llvm "$LK/${1}_main.cpp" -o "$_kp.main.ll"; ccl_xcapped "$CXX" $2 -c "$LK/${1}_main.cpp" -o "p_$1.main.o"
    nm -m "p_$1.main.o" > "$_kp.main.nm" 2>&1; nm -m "p_$1.o" > "$_kp.helper.nm" 2>&1; nm -m "p_$1" > "$_kp.prog.nm" 2>&1; cp "p_$1.got" "$_kp.got"
    command -v lldb > /dev/null && timeout -s KILL 120 lldb --batch -o run -o bt -o 'register read' -o 'disassemble -f' -- "./p_$1" > "$_kp.lldb" 2>&1 ) > /dev/null 2>&1 < /dev/null
  echo "     kept: keep/pair_$1.main.ll, .main.nm, .helper.nm, .prog.nm, .got, .lldb"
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
pair chains "a chain of virtual bases, its constructors in either compiler's unit (1.6.259)"
pair odr "a header's inline functions' static locals and closures, one in the program (1.6.155)" -O2
pair params "a parameter's adjusted type, an inline namespace, a member template's instance and a template-id over a value parameter (1.6.171)"
pair keytab "a class whose key function clang++'s unit defines has that unit's table: one table in the program (1.6.172)"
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
# is the C library's, which the same predefined macros must make the same. The three version macros are each compiler's own:
# __VERSION__, __clang_version__ and __clang_patchlevel__, the Mac job's clang a later patch than the 23.1.6 that the compiler
# stands for (1.6.161). Clang's __HAVE_FUNCTION_MULTI_VERSIONING is left out as well: clang defines it where its runtime library
# is compiler-rt, a Mac's, and the compiler has no function multi-versioning (RULES.md's Not done). MAC_KEEP names a directory that
# keeps each comparison's every line (the CI's logs, 1.6.161)
# ... AND THE SDK'S HEADER THAT A FREESTANDING ONE STANDS FOR (1.6.166): Apple's SDK has a <tgmath.h> of its own, which clang reads
# and the compiler's own stands for, so its guard `__TGMATH_H' and its macros are neither's to compare. The names are found with
# POSIX's [[:space:]]: a Mac's sed reads `[ \t]' as a space, a backslash and the letter t, so `#define tan(x)' gave the name `an',
# and the four macros of <tgmath.h> that begin with t -- tan, tanh, tgamma, trunc -- were compared (the mac job over 1.6.163).
# `OS_OVERLOADABLE' is left out as well: it is `__has_attribute(overloadable)', C's overloading, which the compiler has not
# (RULES.md's Not done) and answers 0 for
dm_own() { { cat "$ROOT/library/include/"*.h "$("$CLANG" -print-resource-dir)/include/"*.h
             for oh in "$ROOT/library/include/"*.h; do [ -n "${SDK:-}" ] && cat "$SDK/usr/include/$(basename "$oh")"; done; } 2>/dev/null |
  sed -n 's/^[[:space:]]*#[[:space:]]*define[[:space:]][[:space:]]*\([A-Za-z_][A-Za-z0-9_]*\).*/\1/p' | { cat; echo OS_OVERLOADABLE; } | LC_ALL=C sort -u > "$D/own.names"; }
dm_keep() { if [ "$1" = own ]; then awk 'NR == FNR { n[$1] = 1; next } { s = $2; sub(/\(.*/, "", s); if (!(s in n)) print }' "$D/own.names" -; else cat; fi; }
dm() {   # dm NAME FILE WHAT [own] [FLAGS]: the lines of -E -dM that cicilang's and clang's differ in, each shown; FLAGS both compilers'
  # shellcheck disable=SC2086
  "$CLANG" ${5:-} -E -dM "$D/$2" 2>/dev/null | grep -v '^#define __VERSION__ \|^#define __clang_version__ \|^#define __clang_patchlevel__ \|^#define __HAVE_FUNCTION_MULTI_VERSIONING ' | dm_keep "$4" | LC_ALL=C sort > "$D/$1.want"
  # shellcheck disable=SC2086
  ( cd "$D" && ccl_xcapped "$CC" ${5:-} -E -dM "$2" ) 2>&1 < /dev/null | grep -v '^#define __VERSION__ \|^#define __clang_version__ \|^#define __clang_patchlevel__ \|^#define __HAVE_FUNCTION_MULTI_VERSIONING ' | dm_keep "$4" | LC_ALL=C sort > "$D/$1.got"
  if cmp -s "$D/$1.got" "$D/$1.want"; then echo "ok   -E -dM: $3: $(wc -l < "$D/$1.want" | tr -d ' ') macros, clang's"
  else printf 'FAIL -E -dM: %s: %s lines differ (- clang only, + cicilang only)\n' "$3" "$(LC_ALL=C comm -3 "$D/$1.want" "$D/$1.got" | wc -l | tr -d ' ')"
    LC_ALL=C comm -3 "$D/$1.want" "$D/$1.got" | sed -e 's/^\t/+ /' -e 's/^\([^+]\)/- \1/' > "$D/$1.diff"
    head -${MAC_DM_LINES:-80} "$D/$1.diff" | cut -c1-200 | sed 's/^/     /'; failures=$((failures + 1))
    if [ -n "${MAC_KEEP:-}" ] && [ -d "$MAC_KEEP" ]; then cp "$D/$1.diff" "$MAC_KEEP/mac-dm-$1.diff"; echo "     (every line: mac-dm-$1.diff)"; fi; fi
}
: > "$D/empty.c"
dm pre empty.c "the predefined macros, the version macros and the multi-versioning one apart"
# THE HOST'S CPU UNDER -march=native AND -mcpu=native (1.6.165): its macros are the host CPU's name's, as clang's, where they
# were the target's default CPU's; the gates' box is x86-64, whose -march=native the driver gate holds
dm native empty.c "-march=native, the host's CPU" "" -march=native
case $(uname -m) in (arm64|aarch64) dm mcpunative empty.c "-mcpu=native, the host's CPU" "" -mcpu=native ;; (*) echo "skip  -E -dM: -mcpu=native: x86-64 takes no -mcpu=, in clang's words and the compiler's" ;; esac
printf 'int main(void) { return 0; }\n' >> "$D/all.c"
dm_own; dm hdrs all.c "the macros of the $hok headers, the freestanding headers' apart" own
# ... AND EACH C FIXTURE THAT THE COMPILE GATE'S LOG, IN MAC_KEEP, NAMES FAIL (1.6.161): its two preprocessed texts, clang's
# and cicilang's, and its build's every line, which the compile gate's line cuts to its first; each text's words apart from it
# (1.6.163: they stood in the text, broke its lines and read as its tokens elsewhere), and the two links' commands, clang's
# reference's and that of cicilang's object, by -###; clang's reference build run too, its exit status and its words, and the
# symbols of both objects that are undefined or weak (1.6.166: an undefined weak function links for no compiler on a Mac, and
# the commands alone did not say that clang's build fails as well); and how each header of the fixture was read, NAME.reads
# (test/reads.sh): a name that the build did not find is in its header's line there, or not in it
if [ -n "${MAC_KEEP:-}" ] && [ -f "$MAC_KEEP/gate-compile.log" ]; then
  mkdir -p "$MAC_KEEP/keep"; kc=0
  for n in $(sed -n 's/^FAIL \([A-Za-z0-9_]*\) .*/\1/p' "$MAC_KEEP/gate-compile.log" | LC_ALL=C sort -u); do
    [ -f "$ROOT/test/c/run/$n.c" ] || continue
    st=""; [ -f "$ROOT/test/c/run/$n.std" ] && st=$(cat "$ROOT/test/c/run/$n.std")
    # shellcheck disable=SC2086
    ( cd "$ROOT/test/c/run" && "$CLANG" ${SDK:+-isysroot $SDK} $st -E "$n.c" > "$MAC_KEEP/keep/$n.clang.i" 2> "$MAC_KEEP/keep/$n.clang.err"
      ccl_xcapped "$CC" $st -E "$n.c" > "$MAC_KEEP/keep/$n.ccl.i" 2> "$MAC_KEEP/keep/$n.ccl.err"; ccl_xcapped "$CC" $st "$n.c" -o "$D/keep_$n" > "$MAC_KEEP/keep/$n.build" 2>&1
      { echo "== clang's build of the fixture, as the compile gate's reference builds it:"; "$CLANG" -w $st -### "$n.c" -o "$D/keep_ref_$n" 2>&1
        echo "== the link of cicilang's object, as ccl_link/3 runs it:"; ccl_xcapped "$CC" $st -c "$n.c" -o "$D/keep_$n.o" > /dev/null 2>&1 && cc -### "$D/keep_$n.o" -o "$D/keep_$n" 2>&1
        echo "== clang's reference build, run:"; "$CLANG" -w $st "$n.c" -o "$D/keep_ref_$n" 2>&1; echo "   exit $?"
        echo "== the undefined and the weak symbols of clang's object, then of cicilang's:"; "$CLANG" -w $st -c "$n.c" -o "$D/keep_ref_$n.o" > /dev/null 2>&1 && nm -m "$D/keep_ref_$n.o" 2>&1 | grep 'undefined\|weak' | grep -v ' _printf$\| _puts$'
        echo "   --"; [ -f "$D/keep_$n.o" ] && nm -m "$D/keep_$n.o" 2>&1 | grep 'undefined\|weak' | grep -v ' _printf$\| _puts$'; } > "$MAC_KEEP/keep/$n.links" 2>&1
      sh "$ROOT/test/reads.sh" "$ROOT/test/c/run/$n.c" $st > "$MAC_KEEP/keep/$n.reads" 2>&1 ) < /dev/null
    kc=$((kc + 1))
  done
  echo "-- kept for their reproduction elsewhere: $kc C fixtures that the compile gate failed (keep/)"
fi
# ... AND THE C LIBRARY'S OWN TEXT THAT THE DRIVER GATE'S CHECKS MEET (1.6.170): clang's -E -dD text of the headers that the checks
# of the fortify words, the formats and the const and pure calls include, in C and in C++, the macros with it -- a check that
# fails on the Mac alone is reproduced on a box with no Mac from the header's own declarations and macros
if [ -n "${MAC_KEEP:-}" ] && [ -d "$MAC_KEEP" ]; then
  mkdir -p "$MAC_KEEP/keep"
  printf '#include <stdio.h>\n#include <stdlib.h>\n#include <string.h>\n#include <strings.h>\n#include <ctype.h>\n#include <wchar.h>\n#include <wctype.h>\n#include <math.h>\n' > "$D/sdkdecls.c"; cp "$D/sdkdecls.c" "$D/sdkdecls.cpp"
  "$CLANG" ${SDK:+-isysroot $SDK} -E -dD "$D/sdkdecls.c" > "$MAC_KEEP/keep/sdkdecls.c.i" 2> "$MAC_KEEP/keep/sdkdecls.c.err" < /dev/null
  "$CLANGXX" ${SDK:+-isysroot $SDK} -E -dD "$D/sdkdecls.cpp" > "$MAC_KEEP/keep/sdkdecls.cpp.ii" 2> "$MAC_KEEP/keep/sdkdecls.cpp.err" < /dev/null
  echo "-- kept for the driver gate's checks: clang's text of the C library's headers, in C and in C++ (keep/sdkdecls.*)"
fi
if [ "$failures" -eq 0 ]; then echo "GREEN: mac"; else echo "RED: $failures failure(s)"; exit 1; fi
