#!/bin/sh
# test/symnet.sh COMPILER [FLAG...] -- FILE... : the Itanium symbols that COMPILER's IR of each FILE defines or declares, a line a
# file, `[name] symbol symbol ...' in sorted order (1.6.171). The driver gate runs it with cicilang++ over test/cpp/symnet_*.cpp
# and holds the lines to test/cpp/symnet.syms, which this script wrote with clang++:
#   sh test/symnet.sh clang++ -std=c++20 --target=x86_64-linux-gnu -- test/cpp/symnet_*.cpp > test/cpp/symnet.syms
# -- x86-64 Linux's symbols, which the gate asks of every host by that target (1.6.174: a Mac's own target names other
# symbols, the mac job over 1.6.171, and `__float128' is no type of arm64's).
# A table's own symbols (_ZTV, _ZTI, _ZTS), a local name's (_ZZ) and an unnamed namespace's are not listed: which unit emits a
# table is the key function's matter, and a local name's are the C++ gate's (test/cpp/link/locals.cpp).
cc=$1; shift; flags=
while [ $# -gt 0 ] && [ "$1" != "--" ]; do flags="$flags $1"; shift; done
shift
for f in "$@"; do
  n=$(basename "$f" .cpp)
  # shellcheck disable=SC2086
  printf '[%s] %s\n' "$n" "$("$cc" $flags -S -emit-llvm -O0 -o - "$f" 2>/dev/null < /dev/null | grep -E '^(define|declare|@)' | sed -e 's/^[^@]*@"\{0,1\}\([A-Za-z0-9_.$]*\).*/\1/' | grep -E '^_Z' | grep -v -E '^_Z(T[VIS]|Z|N12_GLOBAL__N_1)' | LC_ALL=C sort -u | tr '\n' ' ' | sed -e 's/ $//')"
done
