#!/bin/sh
# The driver's gate: bin/cicilang with clang's arguments. GREEN or RED.
#
#   sh test/driver.sh
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/config.sh"
[ -x "$C" ] || { echo "SKIP (no cocolog binary at $C -- set COCOLOG)"; exit 0; }
[ -f "$ROOT/library/cicilang.so" ] || { echo "SKIP (no library/cicilang.so -- sh module/build.sh)"; exit 0; }
D=$(mktemp -d "${TMPDIR:-/tmp}/cicilang-driver-XXXXXX")
trap 'rm -rf "$D"' EXIT
failures=0
check() { if [ "$2" = "$3" ]; then printf 'ok   %-56s %s\n' "$1" "$(echo "$2" | head -1 | cut -c1-40)"; else printf 'FAIL %-56s\n     got  %s\n     want %s\n' "$1" "$2" "$3"; failures=$((failures + 1)); fi; }
cd "$D"    # the store is the user's, from test/config.sh
CICILI="$ROOT/bin/cicilang"; R="$ROOT/test/c"

# C'S WARNINGS AS CLANG'S (1.6.105; ir_ptr_warn/4, ir_cmp_warn/5, ir_arith_warn/5, ir_neg_warn/2, ir_const_conv_warn/3,
# ir_index_warn/2, ck_return_type_warn/3, ir_unused_warn/1, ir_comma_warn/1, ir_warn_order/2, ir_warn/1, dr_warn_by_place/3)
check "C: a pointer of fewer qualifiers at an initializer, an assignment, an argument and a return, at a nested level too, a pointer of another sign and the plain char, a typedef's source by its name, a cast of 0 to a qualified pointer, which is no null pointer constant, a string literal by its array's type, and a pointer compared with an integer, equal and ordered -- clang 23's warnings, built and run (1.6.105)" "$(printf 'void take(int *p) { (void)p; }\nint *give(const int *p) { return p; }\nint main(void) {\n  const int c = 5;\n  const int *pc = &c;\n  int *p = pc;\n  p = pc;\n  take(pc);\n  unsigned *u = p;\n  char *s = (unsigned char *)"a";\n  int **q = 0;\n  const int **pp = 0;\n  q = pp;\n  return *give(&c) - 5 + *p - 5 + (int)*u - 5 + s[0] - 97 + (q == 0 ? 0 : 1);\n}\n' > pq105a.c; printf 'typedef const char *ctext;\nvoid put(char *s) { (void)s; }\nint main(void) {\n  ctext t = "x";\n  put(t);\n  volatile int v = 1;\n  int *pv = &v;\n  signed char *sc = (char *)"y";\n  return *pv - 1 + sc[0] - 121;\n}\n' > pq105b.c; printf 'int main(void) {\n  char *a = (const char *)0;\n  unsigned char *b = "abc";\n  int *c = (void *)0;\n  const void *cv = 0;\n  int *d = (const void *)0;\n  signed char *e = "x";\n  char *f = 0L;\n  b = "def";\n  return (a == 0) + (b != 0) + (c == 0) + (d == 0) + (e != 0) + (f == 0) + (cv == 0);\n}\n' > pq105c.c; printf 'int main(void) {\n  int x = 3, *p = &x;\n  long q = 0;\n  int r = 0;\n  if (p == q) r += 1;\n  if (p < 3) r += 2;\n  if (5 != p) r += 4;\n  r += p > 7;\n  int s = q == p;\n  r += s * 8;\n  return r;\n}\n' > pc105a.c; for n in pq105a pq105b pq105c pc105a; do rm -f $n.x; echo "$n: $("$CICILI" $n.c -o $n.x 2>&1 | grep -E 'warning:' | sed 's/^\([^:]*\):\([0-9]*\): /\2: /' | tr '\n' ' ')$([ -x $n.x ] && { ./$n.x; echo "exit $?"; })"; done)" "$(for n in pq105a pq105b pq105c pc105a; do rm -f $n.r; echo "$n: $(clang $n.c -o $n.r 2>&1 | grep -E 'warning:' | sed 's/^\([^:]*\):\([0-9]*\):[0-9]*: /\2: /' | tr '\n' ' ')$([ -x $n.r ] && { ./$n.r; echo "exit $?"; })"; done)"
check "C: a shift past the width and by a negative count, a shift of a negative value, a signed shift's result, a typedef's operand, a compound shift, a constant's overflow, a negation's, a product's, a division and a remainder by zero -- clang 23's warnings in its order (1.6.105)" "$(printf 'typedef long lg;\nint main(int argc, char **argv) {\n  int x = argc;\n  (void)argv;\n  x = x << 40;\n  x = x >> -1;\n  x = -1 << 2;\n  x = 0x40000000 << 2;\n  x = (lg)-1 << 3;\n  x <<= 33;\n  long long w = 1LL << 70;\n  return x + (int)w;\n}\n' > sh105a.c; printf 'int main(int argc, char **argv) {\n  int x = argc;\n  (void)argv;\n  x = 2147483647 + 1;\n  x = -(-2147483647 - 1);\n  x = 65536 * 65536;\n  x = x / 0;\n  x = x %% 0;\n  x /= 0;\n  unsigned u = 4294967295u + 1;\n  return x + (int)u;\n}\n' > ov105a.c; for n in sh105a ov105a; do rm -f $n.x; echo "$n: $("$CICILI" -fsyntax-only $n.c -o $n.x 2>&1 | grep -E 'warning:|note:|^In file included' | sed 's/^\([^:]*\):\([0-9]*\): /\2: /' | tr '\n' ' ')$([ -x $n.x ] && { ./$n.x; echo "exit $?"; })"; done)" "$(for n in sh105a ov105a; do rm -f $n.r; echo "$n: $(clang -fsyntax-only $n.c -o $n.r 2>&1 | grep -E 'warning:|note:|^In file included' | sed 's/^\([^:]*\):\([0-9]*\):[0-9]*: /\2: /' | tr '\n' ' ')$([ -x $n.r ] && { ./$n.r; echo "exit $?"; })"; done)"
check "C: a constant that its target does not hold -- a global's, a typedef's, a const and a volatile one's, an argument's, a return's, an assignment's, a short's -- named by the target with no qualifier, said at once where the sign alone changed, built and run (1.6.105)" "$(printf 'typedef unsigned char u8;\ntypedef int myint;\nunsigned char g1 = 300;\nconst u8 g2 = 301;\nchar f(char c) { return c; }\nchar r(void) { return 600; }\nint main(void) {\n  unsigned char c = 302;\n  u8 d = 303;\n  const u8 e = 304;\n  volatile signed char s = 200;\n  c = 400;\n  short h = 70000;\n  unsigned short us = -1;\n  unsigned char z = (myint)305;\n  return g1 + g2 + c + d + e + s + f(500) + r() + h + (us == 65535) + z - 493;\n}\n' > cv105a.c; for n in cv105a; do rm -f $n.x; echo "$n: $("$CICILI" $n.c -o $n.x 2>&1 | grep -E 'warning:|note:|^In file included' | sed 's/^\([^:]*\):\([0-9]*\): /\2: /' | tr '\n' ' ')$([ -x $n.x ] && { ./$n.x; echo "exit $?"; })"; done)" "$(for n in cv105a; do rm -f $n.r; echo "$n: $(clang $n.c -o $n.r 2>&1 | grep -E 'warning:|note:|^In file included' | sed 's/^\([^:]*\):\([0-9]*\):[0-9]*: /\2: /' | tr '\n' ' ')$([ -x $n.r ] && { ./$n.r; echo "exit $?"; })"; done)"
check "C: a constant index past the bound and before it, a row's, with the note of the array's declaration, a local's and a global's, and none for one past the end, a trailing member and code no path reaches, built and run (1.6.105)" "$(printf 'struct tail { int n; int t[1]; };\nint gq[2];\nint main(void) {\n  int a[2] = {1, 2};\n  int m[2][3] = {{0}};\n  struct tail s = {1, {2}};\n  int *e = &a[2];\n  int k = a[1] + s.t[0] + (int)(e - a) + m[1][2];\n  if (k > 100) { k += gq[4]; k += a[3]; k += a[-1]; k += m[2][0]; k += m[1][5]; k += s.t[5]; }\n  return k;\n}\n' > ab105a.c; for n in ab105a; do rm -f $n.x; echo "$n: $("$CICILI" $n.c -o $n.x 2>&1 | grep -E 'warning:|note:|^In file included' | sed 's/^\([^:]*\):\([0-9]*\): /\2: /' | tr '\n' ' ')$([ -x $n.x ] && { ./$n.x; echo "exit $?"; })"; done)" "$(for n in ab105a; do rm -f $n.r; echo "$n: $(clang $n.c -o $n.r 2>&1 | grep -E 'warning:|note:|^In file included' | sed 's/^\([^:]*\):\([0-9]*\):[0-9]*: /\2: /' | tr '\n' ' ')$([ -x $n.r ] && { ./$n.r; echo "exit $?"; })"; done)"
check "C: a non-void function whose end a path reaches -- none, some, a call of a function whose body returns never, a switch whose default calls one -- and none where the paths return, exit or loop, built and run (1.6.105)" "$(printf '#include <stdlib.h>\nstatic void die(int c) { exit(c); }\nstatic int none(int x) { (void)x; }\nstatic int some(int x) { if (x) return 1; }\nstatic int dies(int x) { if (x > 1) return 2; die(x); }\nstatic int sw(int x) { switch (x) { case 1: return 1; default: die(3); } }\nstatic int ok(int x) { if (x) return 1; else return 2; }\nstatic int okexit(int x) { if (x) return 1; exit(4); }\nstatic int loops(int x) { for (;;) { if (x) return x; x++; } }\nint main(void) { return some(1) + dies(2) + sw(1) + ok(0) + okexit(1) + loops(1) - 9 + (0 ? none(0) : 0); }\n' > rt105a.c; printf '#include <stdlib.h>\nstatic void die(int c) { exit(c); }\nstatic int a(int x) { if (x) return 1; else return 2; die(3); }\nstatic int b(int x) { if (x) return 1; die(3); }\nstatic int c(int x) { die(x); }\nstatic int d(int x) { switch (x) { case 1: return 1; default: die(2); } }\nstatic int e(int x) { while (x) die(x); return 0; }\nstatic int g(int x) { if (x) die(1); else die(2); }\nstatic int h(int x) { { die(x); } }\nint main(void) { return a(1) + b(1) + c(0) + d(1) + e(0) + g(0) + h(0); }\nstatic int i(int x) { switch (x) { case 1: return 1; default: return 2; } }\nstatic int j(int x) { switch (x) { case 1: return 1; default: die(2); break; } }\nstatic int k(int x) { switch (x) { default: die(1); case 2: return 2; } }\nstatic int m(int x) { switch (x) { case 1: return 1; case 2: die(2); } }\nint n(void) { return i(1) + j(1) + k(2) + m(1); }\n' > cm105b.c; printf '#include <stdlib.h>\nstatic int a(int x) { switch (x) { case 1: return 1; case 2: return 2; } }\nstatic int b(int x) { switch (x) { case 1: return 1; case 2: exit(2); } }\nstatic int c(int x) { switch (x) { case 1: return 1; default: return 2; } }\nstatic int d(int x) { switch (x) { case 1: return 1; case 2: break; default: return 2; } }\nint main(void) { return a(1) + b(1) + c(1) + d(1); }\n' > cm105f.c; for n in rt105a cm105b cm105f; do rm -f $n.x; echo "$n: $("$CICILI" $n.c -o $n.x 2>&1 | grep -E 'warning:|note:|^In file included' | sed 's/^\([^:]*\):\([0-9]*\): /\2: /' | tr '\n' ' ')$([ -x $n.x ] && { ./$n.x; echo "exit $?"; })"; done)" "$(for n in rt105a cm105b cm105f; do rm -f $n.r; echo "$n: $(clang $n.c -o $n.r 2>&1 | grep -E 'warning:|note:|^In file included' | sed 's/^\([^:]*\):\([0-9]*\):[0-9]*: /\2: /' | tr '\n' ' ')$([ -x $n.r ] && { ./$n.r; echo "exit $?"; })"; done)"
check "C: a value thrown away -- a name, a comparison with clang's note where its left operand is an lvalue, a comma's left operand wherever the comma stands, a for's init -- and none for a cast to void, a call and the effects, built and run (1.6.105)" "$(printf 'int f(int a) { return a; }\nint main(void) {\n  int x = 1, y = 2, a[2] = {0, 0};\n  const int c = 3;\n  x;\n  x == 1;\n  1 == x;\n  x != 1;\n  x < y;\n  a[0] == 1;\n  c == 3;\n  f(1) == 1;\n  (void)x;\n  x, y;\n  y = (x, 3);\n  y = (x == 1, 4);\n  y += f((x, 5));\n  for (x == 1; x < 2; x++) ;\n  for (x = 0, y = 1; x < 2; x++, y++) ;\n  return x + y - 6;\n}\n' > un105a.c; printf 'int f(int a) { return a; }\nint main(void) {\n  int x = 1, y = 2;\n  x, y;\n  1, f(2);\n  y = (x, 3);\n  y = (x == 1, 4);\n  f((x, 5));\n  for (x = 0, y = 1; x < 2; x++, y++) ;\n  y = ((void)x, 6);\n  return (x < y, 0);\n}\n' > cm105a.c; for n in un105a cm105a; do rm -f $n.x; echo "$n: $("$CICILI" $n.c -o $n.x 2>&1 | grep -E 'warning:|note:|^In file included' | sed 's/^\([^:]*\):\([0-9]*\): /\2: /' | tr '\n' ' ')$([ -x $n.x ] && { ./$n.x; echo "exit $?"; })"; done)" "$(for n in un105a cm105a; do rm -f $n.r; echo "$n: $(clang $n.c -o $n.r 2>&1 | grep -E 'warning:|note:|^In file included' | sed 's/^\([^:]*\):\([0-9]*\):[0-9]*: /\2: /' | tr '\n' ' ')$([ -x $n.r ] && { ./$n.r; echo "exit $?"; })"; done)"
check "C: the order of the warnings -- each function's warnings at once, then the held ones, then its end's, a global's at its line, an own header's at its #include with its include line (1.6.105)" "$(printf 'static int hf(int x) {\n  x;\n  unsigned char c = 400;\n  return x + c - 144;\n}\nstatic int hg(int x) { if (x) return 1; }\n' > ord105a.h; printf 'unsigned char g1 = 300;\nint f1(int x) { x; x == 1; if (x > 9) return 1 << 40; return 0; }\n#include "ord105a.h"\nint g2[2] = {1, 2, 3};\nint f2(int *p, long q) {\n  int a[1] = {0};\n  if (p == q) return 1 / a[0];\n  if (p < 3) a[2] = 1;\n  return 2147483647 + 1 > 0;\n}\nint main(void) { return f1(1) + hf(1) + hg(1) + f2(0, 0) + g1 - 44 + g2[0] - 1; }\n' > ord105a.c; printf 'int g(int x) {\n  int a[2];\n  x;\n  x == 1;\n  int y = 1 / 0;\n  unsigned char c = 300;\n  a[3] = 1;\n  y = 1 << 40;\n  y = -1 << 2;\n  y = 2147483647 + 1;\n  y = 1 << 31 << 1;\n  int *p = 0; long q = 0; const int *cp = &x; p = cp;\n  if (p == q) y = 2;\n  if (p < 5) y = 3;\n  y = (x, 4);\n  if (x) return y;\n}\nint h(int x) { x; x == 2; }\nint main(void) { return g(1) + h(1); }\n' > cm105e.c; for n in ord105a cm105e; do rm -f $n.x; echo "$n: $("$CICILI" -fsyntax-only $n.c -o $n.x 2>&1 | grep -E 'warning:|note:|^In file included' | sed 's/^\([^:]*\):\([0-9]*\): /\2: /' | tr '\n' ' ')$([ -x $n.x ] && { ./$n.x; echo "exit $?"; })"; done)" "$(for n in ord105a cm105e; do rm -f $n.r; echo "$n: $(clang -fsyntax-only $n.c -o $n.r 2>&1 | grep -E 'warning:|note:|^In file included' | sed 's/^\([^:]*\):\([0-9]*\):[0-9]*: /\2: /' | tr '\n' ' ')$([ -x $n.r ] && { ./$n.r; echo "exit $?"; })"; done)"
check "C: no held warning in code that no path reaches -- after a return, a call that does not return and a break, in an if (0), a while (0), the arm that a constant conditional and && and || do not take, a label that only a later goto names -- and none in a cleanup's call of a const object, built and run (1.6.105)" "$(printf '#include <stdlib.h>\nstatic void bye(int *p) { (void)p; }\nint g(int x) {\n  int a[2] = {0, 0};\n  if (x > 5) { return 1; x / 0; }\n  if (0) { x = x / 0; a[3] = 1; }\n  while (0) { x = 1 << 40; }\n  x = 0 && (x / 0);\n  x = 1 || (x %% 0);\n  x = 0 ? x / 0 : 1;\n  if (x > 9) { exit(1); x = 2 / 0; }\n  for (;;) { break; x = 3 / 0; }\n  if (0) { x == 1; }\n  const int k __attribute__((cleanup(bye))) = 7;\n  return x + a[0] + k - 8;\nL: x = 4 / 0;\n  goto L;\n}\nint main(void) { return g(1); }\n' > ur105a.c; for n in ur105a; do rm -f $n.x; echo "$n: $("$CICILI" $n.c -o $n.x 2>&1 | grep -E 'warning:|note:|^In file included' | sed 's/^\([^:]*\):\([0-9]*\): /\2: /' | tr '\n' ' ')$([ -x $n.x ] && { ./$n.x; echo "exit $?"; })"; done)" "$(for n in ur105a; do rm -f $n.r; echo "$n: $(clang $n.c -o $n.r 2>&1 | grep -E 'warning:|note:|^In file included' | sed 's/^\([^:]*\):\([0-9]*\):[0-9]*: /\2: /' | tr '\n' ' ')$([ -x $n.r ] && { ./$n.r; echo "exit $?"; })"; done)"
check "C: a constant's conversion to a target with qualifiers and a typedef, and the shifts of a negative value through a typedef's cast and of __int128 (1.6.105)" "$(printf 'typedef unsigned char u8;\ntypedef __int128 i128;\nconst unsigned char C = 300;\nconst u8 D = 301;\nvolatile u8 E = 302;\nint main(void) {\n  const u8 a = 303;\n  const char b = 304;\n  i128 y = -(i128)1 << 100;\n  __int128 z = -(__int128)1 << 3;\n  long w = -1L << 3;\n  return a + b + C + D + E + (int)(y >> 120) + (int)z + (int)w;\n}\n' > cm105c.c; printf 'typedef __int128 i128;\ntypedef long lg;\nint main(void) {\n  __int128 a = -(i128)1 << 3;\n  i128 b = -(__int128)1 << 3;\n  long c = -(lg)1 << 3;\n  i128 d = -(i128)1 << 100;\n  __int128 e = (i128)-1 << 3;\n  return (int)a + (int)b + (int)c + (int)(d >> 120) + (int)e;\n}\n' > cm105d.c; for n in cm105c cm105d; do rm -f $n.x; echo "$n: $("$CICILI" -fsyntax-only $n.c -o $n.x 2>&1 | grep -E 'warning:|note:|^In file included' | sed 's/^\([^:]*\):\([0-9]*\): /\2: /' | tr '\n' ' ')$([ -x $n.x ] && { ./$n.x; echo "exit $?"; })"; done)" "$(for n in cm105c cm105d; do rm -f $n.r; echo "$n: $(clang -fsyntax-only $n.c -o $n.r 2>&1 | grep -E 'warning:|note:|^In file included' | sed 's/^\([^:]*\):\([0-9]*\):[0-9]*: /\2: /' | tr '\n' ' ')$([ -x $n.r ] && { ./$n.r; echo "exit $?"; })"; done)"
check "C: a static object's initializer that is no constant -- a call, a variable's value, a division and a remainder by zero, a global's and a static local's -- refused at its line in clang 23's words, the declaration's warnings and the function's held ones said after the error (1.6.105)" "$(printf 'int f(void);\nint a = 1;\nint g = f();\nint main(void) { return g; }\n' > gi105a.c; printf 'int b = 1;\nint c = b + 1;\nint main(void) { return c; }\n' > gi105b.c; printf 'unsigned char u = 300;\nint h = 8 / 0;\nint main(void) { return h + u; }\n' > gi105c.c; printf 'int main(void) {\n  static unsigned char s = 300;\n  static int t = 5 %% 0;\n  return s + t;\n}\n' > gi105d.c; for n in gi105a gi105b gi105c gi105d; do rm -f $n.x; echo "$n: $("$CICILI" -fsyntax-only $n.c -o $n.x 2>&1 | grep -E 'warning:|note:|error:|^In file included' | sed 's/^\([^:]*\):\([0-9]*\): /\2: /' | tr '\n' ' ')$([ -x $n.x ] && { ./$n.x; echo "exit $?"; })"; done)" "$(for n in gi105a gi105b gi105c gi105d; do rm -f $n.r; echo "$n: $(clang -fsyntax-only $n.c -o $n.r 2>&1 | grep -E 'warning:|note:|error:|^In file included' | sed 's/^\([^:]*\):\([0-9]*\):[0-9]*: /\2: /' | tr '\n' ' ')$([ -x $n.r ] && { ./$n.r; echo "exit $?"; })"; done)"
check "C: the warnings of 1.6.105 not said under -w, and said at each build over the IR store (1.6.105)" "$(rm -f ord105a.o; "$CICILI" -w -c ord105a.c -o ord105a.o 2>&1 | grep -c 'warning:'; for i in 1 2; do "$CICILI" -c ord105a.c -o ord105a.o 2>&1 | grep -c 'warning:'; done)" "$(clang -w -fsyntax-only ord105a.c 2>&1 | grep -c 'warning:'; for i in 1 2; do clang -fsyntax-only ord105a.c 2>&1 | grep -c 'warning:'; done)"
# #pragma pack'S CAP ACROSS THE PROGRAM'S OWN HEADERS AND ITS WARNING, C'S EXCESS ITEMS OF AN INITIALIZER AS CLANG'S WARNINGS, C'S
# INCOMPATIBLE POINTERS' FLAGS AND A FUNCTION BY ITS TYPE, C++'S UNAVAILABLE VIRTUAL CALL AND MEMBER ADDRESS, AND AN ENUMERATOR'S BIT
# BUILTIN OVER A GLOBAL'S NAME, AS CLANG HAS THEM (1.6.104; ccl_pack_start/2, pp_pack_before/2, pp_pack_after/4, ir_excess_warn/1,
# ir_gexcess_cut/3, dr_ir_warnings/1, cpp_unavailable_use/1, cpp_unavailable_address/1, dr_syn_global_type/2)
check "C: #pragma pack's cap at the program's own header's #include, a cap that a header leaves -- pushed, popped, set -- taken by its includer with clang's warning, a header that the capped header includes, a header's own cap around its #include, built and run (1.6.104)" "$(printf 'struct hs { char c; int i; };\n' > ph104a.h; printf '#pragma pack(push, 2)\n' > ph104b.h; printf '#pragma pack(pop)\nstruct hs { char c; int i; };\n' > ph104c.h; printf '#pragma pack(4)\nstruct hs { char c; double d; };\n' > ph104d.h; printf '#include "ph104f.h"\nstruct as { char c; int i; };\n' > ph104e.h; printf 'struct bs { char c; long l; };\n' > ph104f.h; printf '#pragma pack(push, 1)\n#include "ph104h.h"\n#pragma pack(pop)\nstruct as { char c; int i; };\n' > ph104g.h; printf '#ifndef PH104H\n#define PH104H\nstruct bs { char c; long l; };\n#endif\n' > ph104h.h; printf '#pragma pack(push, 4)\nstruct hs { char c; double d; };\n#pragma pack(pop)\n' > ph104i.h; printf '#pragma pack(push, 1)\n#include "ph104a.h"\n#pragma pack(pop)\nstruct ms { char c; int i; };\nint main(void) { return sizeof(struct hs) * 16 + sizeof(struct ms); }\n' > pa104a.c; printf '#include "ph104b.h"\nstruct ms { char c; int i; };\n#pragma pack(pop)\nstruct ns { char c; int i; };\nint main(void) { return sizeof(struct ms) * 16 + sizeof(struct ns); }\n' > pa104b.c; printf '#pragma pack(push, 1)\n#include "ph104c.h"\nstruct ms { char c; int i; };\nint main(void) { return sizeof(struct hs) * 16 + sizeof(struct ms); }\n' > pa104c.c; printf '#pragma pack(1)\n#include "ph104d.h"\nstruct ms { char c; double d; };\nint main(void) { return sizeof(struct hs) * 16 + sizeof(struct ms); }\n' > pa104d.c; printf '#pragma pack(push, 2)\n#include "ph104e.h"\n#pragma pack(pop)\nstruct ms { char c; int i; };\nint main(void) { return sizeof(struct as) * 32 + sizeof(struct bs) * 2 + sizeof(struct ms); }\n' > pa104e.c; printf '#include "ph104g.h"\n#include "ph104h.h"\nstruct ms { char c; int i; };\nint main(void) { return sizeof(struct as) * 16 + sizeof(struct bs); }\n' > pa104f.c; printf '#pragma pack(push, 2)\n#include "ph104i.h"\nstruct ms { char c; double d; };\n#pragma pack(pop)\nstruct ns { char c; double d; };\nint main(void) { return sizeof(struct hs) * 16 + sizeof(struct ms) + sizeof(struct ns); }\n' > pa104g.c; printf '#pragma pack(push, 2)\n#pragma pack(push, 1)\n#include "ph104c.h"\nstruct ms { char c; int i; };\nint main(void) { return sizeof(struct hs) * 16 + sizeof(struct ms); }\n' > pa104h.c; printf '#include "ph104a.h"\nint main(void) { return sizeof(struct hs); }\n' > pa104z.c; for n in pa104a pa104b pa104c pa104d pa104e pa104f pa104g pa104h; do rm -f $n.x; echo "$n: $("$CICILI" $n.c -o $n.x 2>&1 | awk '/warning:/ && !d { print; d = 1 }' | sed 's/^[^:]*:\([0-9]*\): warning:/\1: warning:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in pa104a pa104b pa104c pa104d pa104e pa104f pa104g pa104h; do rm -f $n.r; echo "$n: $(clang $n.c -o $n.r 2>&1 | awk '/warning:/ && !d { print; d = 1 }' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: warning:/\1: warning:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C++: #pragma pack's cap at the program's own header's #include and the caps that headers leave, built and run (1.6.104)" "$(for n in pa104a pa104b pa104c pa104e; do cp $n.c $n.cpp; rm -f $n.x; echo "$n: $("${CICILI}++" $n.cpp -o $n.x 2>&1 | awk '/warning:/ && !d { print; d = 1 }' | sed 's/^[^:]*:\([0-9]*\): warning:/\1: warning:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in pa104a pa104b pa104c pa104e; do rm -f $n.r; echo "$n: $(clang++ $n.cpp -o $n.r 2>&1 | awk '/warning:/ && !d { print; d = 1 }' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: warning:/\1: warning:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C: a header read with no cap and then under a cap, over the store, its layout at each build the cap's at its #include -- under -g, whose IR the IR store holds not, too, and in a command of two files, the second's read served from the store (1.6.104)" "$(for n in pa104z pa104a pa104z pa104a; do rm -f $n.x; "$CICILI" -w $n.c -o $n.x > /dev/null 2>&1; ./$n.x; echo "$n: $?"; done; rm -f pa104a.x; "$CICILI" -w -g pa104a.c -o pa104a.x > /dev/null 2>&1; ./pa104a.x; echo "pa104a -g: $?"; rm -f pa104a.o pa104z.o pz.x; "$CICILI" -w -g -c pa104a.c pa104z.c > /dev/null 2>&1; cc pa104z.o -o pz.x > /dev/null 2>&1; ./pz.x; echo "pa104z -g -c: $?")" "$(for n in pa104z pa104a pa104z pa104a; do rm -f $n.r; clang -w $n.c -o $n.r > /dev/null 2>&1; ./$n.r; echo "$n: $?"; done; rm -f pa104a.r; clang -w -g pa104a.c -o pa104a.r > /dev/null 2>&1; ./pa104a.r; echo "pa104a -g: $?"; rm -f pa104a.o pa104z.o pz.r; clang -w -g -c pa104a.c pa104z.c > /dev/null 2>&1; clang pa104z.o -o pz.r > /dev/null 2>&1; ./pz.r; echo "pa104z -g -c: $?")"
check "C: an initializer's excess items -- an array's, a struct's, a scalar's here and at file scope, a literal's, a union's, a compound literal's, a static's, a nested list's, a call among them, a designator after them, here and at file scope, and a global's designated items elided into their element's braces, which no excess ends -- clang's warnings, each object holding what clang's holds, built and run (1.6.104)" "$(printf 'int a[2] = {1, 2, 3};\nint main(void) { return a[0] * 16 + a[1] + (int)sizeof a; }\n' > xe104a.c; printf 'struct s { int x, y; };\nstruct s g = {1, 2, 3};\nint main(void) { return g.x * 16 + g.y; }\n' > xe104b.c; printf 'int gs = {6, 7};\nint main(void) { int v = {4, 5}; return v * 16 + gs; }\n' > xe104c.c; printf 'int main(void) { char c[2] = "abc"; return c[0] + c[1] - 190; }\n' > xe104d.c; printf 'int main(void) { int a[2] = {7, 8, 9, 10}; struct { int x; } s = {1, 2}; return a[0] * 16 + a[1] + s.x; }\n' > xe104e.c; printf 'struct p { int a[2]; int b; };\nstruct p g[1] = {{{1, 2, 3}, 4}, {{5}, 6}};\nint main(void) { return g[0].a[0] * 64 + g[0].a[1] * 8 + g[0].b; }\n' > xe104f.c; printf 'int main(void) { int *p = (int[2]){1, 2, 3}; char s[3] = "abcd"; static int t[1] = {5, 6}; return p[0] + p[1] * 4 + (s[2] - 96) * 16 + t[0] * 32; }\n' > xe104g.c; printf 'static char g[3] = "hello";\nunion u { int i; char c; } h = {1, 2};\nint main(void) { return g[0] - 100 + h.i; }\n' > xe104h.c; printf 'int n;\nint f(int x) { n = x; return x; }\nint main(void) { int a[1] = {1, f(3)}; return a[0] + n * 16; }\n' > xe104i.c; printf 'int g[2] = {1, 2, 3, [0] = 9};\nstruct s { int x; int y; } v = {1, 2, 3, .x = 7};\nint main(void) { int l[2] = {1, 2, 3, [0] = 9}; return g[0] * 64 + v.x * 16 + l[0] * 4; }\n' > xe104j.c; printf 'int main(void) { union { int i; char c; } u = {1, 2}; struct { struct { int a; } in; int b; } s = {{1, 2}, 3}; return u.i * 16 + s.in.a * 4 + s.b; }\n' > xe104k.c; printf 'int gc[2][3] = {[1] = 7, 8, 9};\nstruct Q { int a, b; };\nstruct R { int z; struct Q q; int c; };\nstruct R gd = {.q = 1, 2, 3};\nint main(void) { return gc[1][2] * 16 + gd.q.b * 4 + gd.c; }\n' > xe104l.c; for n in xe104a xe104b xe104c xe104d xe104e xe104f xe104g xe104h xe104i xe104j xe104k xe104l; do rm -f $n.x; echo "$n: $("$CICILI" $n.c -o $n.x 2>&1 | grep 'warning:' | sed 's/^[^:]*:\([0-9]*\): warning:/\1: warning:/' | tr '\n' ' ')$([ -x $n.x ] && { ./$n.x; echo "exit $?"; })"; done)" "$(for n in xe104a xe104b xe104c xe104d xe104e xe104f xe104g xe104h xe104i xe104j xe104k xe104l; do rm -f $n.r; echo "$n: $(clang $n.c -o $n.r 2>&1 | grep 'warning:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: warning:/\1: warning:/' | tr '\n' ' ')$([ -x $n.r ] && { ./$n.r; echo "exit $?"; })"; done)"
check "C: the excess items of the program's own header, its warnings in the header's name after the include that brought it, said once (1.6.104)" "$(printf 'static int ht[1] = {1, 2};\nstatic int hf(void) {\n  int a[1] = {3, 4};\n  return a[0];\n}\n' > xh104.h; printf '#include "xh104.h"\nint main(void) { return ht[0] * 16 + hf(); }\n' > xb104.c; rm -f xb104.x; "$CICILI" xb104.c -o xb104.x 2>&1 | grep -E 'warning:|^In file included'; ./xb104.x; echo "exit $?")" "$(rm -f xb104.r; clang xb104.c -o xb104.r 2>&1 | grep -E 'warning:|^In file included' | sed 's/^\([^:]*\):\([0-9]*\):[0-9]*: warning:/\1:\2: warning:/'; ./xb104.r; echo "exit $?")"
check "C: the excess items' warning not said under -w, and said at each build over the store, the IR store's too (1.6.104)" "$("$CICILI" -w -fsyntax-only xe104a.c 2>&1 | grep -c 'warning:'; for i in 1 2; do env -u CICILANG_NO_IR_CACHE "$CICILI" -c xe104a.c -o xe104a.o 2>&1 | grep -c 'warning:'; done)" "$(clang -w -fsyntax-only xe104a.c 2>&1 | grep -c 'warning:'; for i in 1 2; do clang -fsyntax-only xe104a.c 2>&1 | grep -c 'warning:'; done)"
check "C++: an initializer's excess items -- an array's, a struct's, a scalar's, a literal's, a union's -- refused in clang++'s words, as before (1.6.104)" "$(for nb in 'xc104a:int a[2] = {1, 2, 3};\nint main() { return a[0]; }\n' 'xc104b:struct s { int x, y; };\ns g = {1, 2, 3};\nint main() { return g.x; }\n' 'xc104c:int main() { int v = {4, 5}; return v; }\n' 'xc104d:int main() { char c[2] = "abc"; return c[0]; }\n' 'xc104e:union u { int i; char c; };\nu h = {1, 2};\nint main() { return h.i; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; rm -f $n.x; echo "$n.cpp: $("${CICILI}++" $n.cpp -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in xc104a xc104b xc104c xc104d xc104e; do rm -f $n.r; echo "$n.cpp: $(clang++ -w $n.cpp -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C: incompatible pointers with clang's flag -- a return, a function at an initializer and an assignment, a typedef's name, a call, a record's pointer, a function at a call and a return, a function's address -- in clang 23's words (1.6.104)" "$(for nb in 'pf104a:char *r(int *p) { return p; }\nint main(void) { return 0; }\n' 'pf104b:int g(int x) { return x; }\nint main(void) { void (*f)(void) = g; return f != 0; }\n' 'pf104c:typedef int I;\nint main(void) { I *ip; char c[2]; ip = c; return ip != 0; }\n' 'pf104d:void h(int *p) { (void)p; }\nint main(void) { long v = 0; h(&v); return 0; }\n' 'pf104e:struct A { int a; };\nstruct B { int b; };\nint main(void) { struct A x; struct B *p = &x; return p != 0; }\n' 'pf104f:int f1(int x) { return x; }\nint main(void) { int (*p)(void); p = f1; return p != 0; }\n' 'pf104g:int g(int x) { return x; }\nvoid h(void (*p)(void)) { (void)p; }\nint main(void) { h(g); return 0; }\n' 'pf104h:int g(int x) { return x; }\nvoid (*r(void))(void) { return g; }\nint main(void) { return r() != 0; }\n' 'pf104i:int g(int x) { return x; }\nint main(void) { void (*f)(void) = &g; return f != 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; rm -f $n.x; echo "$n.c: $("$CICILI" $n.c -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in pf104a pf104b pf104c pf104d pf104e pf104f pf104g pf104h pf104i; do rm -f $n.r; echo "$n.c: $(clang -w $n.c -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C++: a function marked unavailable -- its member's address, a virtual call through a reference and a pointer, a member's address with a message, a C++11 attribute's -- refused in clang++'s words, and the overrider's call and address built (1.6.104)" "$(for nb in 'un104a:struct S { int g() __attribute__((unavailable)); };\nint S::g() { return 2; }\nint main() { S s; int (S::*p)() = &S::g; return (s.*p)(); }\n' 'un104b:struct S { virtual int f() __attribute__((unavailable("no"))) { return 1; } };\nstruct T : S { int f() override { return 2; } };\nint main() { T t; S &s = t; return s.f(); }\n' 'un104c:struct S { virtual int f() __attribute__((unavailable("no"))) { return 1; } };\nstruct T : S { int f() override { return 2; } };\nint main() { T t; S *p = &t; return p->f(); }\n' 'un104d:struct S { int g() __attribute__((unavailable("gone"))) { return 1; } };\nint main() { auto p = &S::g; return p != nullptr; }\n' 'un104e:struct S { virtual int f() __attribute__((unavailable("no"))) { return 1; } virtual ~S() {} };\nstruct T : S { int f() override { return 2; } };\nint main() { T t; int (T::*p)() = &T::f; return t.f() * 16 + (t.*p)(); }\n' 'un104f:struct S { [[clang::unavailable("x")]] virtual int f(); virtual int g() { return 3; } };\nint S::f() { return 1; }\nstruct T : S { int g() override { return 4; } };\nint main() { T t; S &s = t; return s.g() * 16 + (s.f(), 0); }\n' 'un104g:struct S { [[clang::unavailable("x")]] virtual int f(); virtual int g() { return 3; } };\nint S::f() { return 1; }\nstruct T : S { int g() override { return 4; } };\nint main() { T t; S &s = t; return s.g(); }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; rm -f $n.x; echo "$n.cpp: $("${CICILI}++" $n.cpp -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in un104a un104b un104c un104d un104e un104f un104g; do rm -f $n.r; echo "$n.cpp: $(clang++ -w $n.cpp -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C: an enumerator's bit builtin over a global's name -- a pointer, a const pointer among a file's other items, a floating global for a g form, a line's second declarator -- in clang 23's words, and an integer global that folds not (1.6.104)" "$(for nb in 'en104a:int *p;\nenum { A = __builtin_popcount(p) };\nint main(void) { return A; }\n' 'en104b:struct s { int a; };\nint f(void) { return 1; }\nstatic const long *q, r;\nenum { A = 1, B = __builtin_popcountl(q) };\nint main(void) { return A; }\n' 'en104c:double d;\nenum { A = __builtin_clzg(d) };\nint main(void) { return A; }\n' 'en104d:unsigned u = 5;\nenum { A = __builtin_popcount(u) };\nint main(void) { return A; }\n' 'en104e:long x, *q;\nenum { A = __builtin_popcountl(q) };\nint main(void) { return A; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; rm -f $n.x; echo "$n.c: $("$CICILI" $n.c -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in en104a en104b en104c en104d en104e; do rm -f $n.r; echo "$n.c: $(clang -w $n.c -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
# GCC'S MODE, A WEAK ALIAS'S AMBIGUOUS NAME AS A VALUE, C++'S init_priority, -isystem, -iquote AND -idirafter, A LIBRARY HEADER'S POISON AND
# A POISONED NAME IN A DIRECTIVE, A LOOP THAT A GOTO ENTERS AND WHOSE BODY BREAKS, AN ENUMERATOR'S BIT BUILTIN OPERAND AND #pragma pack'S
# WARNINGS, AS CLANG HAS THEM (1.6.103; ccl_mode_note/2, ccl_mode_take/2, ir_weak_amb_value/1, cpp_ginit_put/4, ccl_resolve_include/3,
# pp_hdr_poison/2, pp_dir_poison/3, ck_loop_depth/3, dr_syn_bit_fault/2, pp_pack_note/2)
check "C: GCC's mode -- QI, HI, SI, DI, TI, word, pointer and byte of the base's sign, SF and DF, a wrap of each, a declared object of mode HI, glibc's register_t -- built and run, and an unknown mode, a floating base of an integer mode, an integer base of a floating one, a record and no argument, in clang's words (1.6.103)" "$(for nb in 'm103a:typedef int q __attribute__((mode(QI)));\ntypedef int h __attribute__((mode(HI)));\ntypedef int s __attribute__((mode(SI)));\nint main(void) { return sizeof(q) + sizeof(h) * 10 + sizeof(s) * 40; }\n' 'm103b:typedef int d __attribute__((mode(DI)));\ntypedef unsigned t __attribute__((__mode__(__TI__)));\nint main(void) { return sizeof(d) + sizeof(t) * 10; }\n' 'm103c:typedef int w __attribute__((mode(word)));\ntypedef unsigned p __attribute__((mode(pointer)));\ntypedef int b __attribute__((mode(byte)));\nint main(void) { return sizeof(w) + sizeof(p) * 10 + sizeof(b) * 100; }\n' 'm103d:typedef double sf __attribute__((mode(SF)));\ntypedef float df __attribute__((mode(DF)));\nint main(void) { sf x = 1.5; df y = 2.25; return sizeof(sf) + sizeof(df) * 10 + (int)(x + y); }\n' 'm103e:typedef int q __attribute__((mode(QI)));\ntypedef unsigned uq __attribute__((mode(QI)));\ntypedef unsigned uw __attribute__((mode(word)));\nlong v __attribute__((mode(HI)));\nint main(void) { q a = 127; uq u = 255; a++; u++; v = 70000; return (a == -128) * 2 + (u == 0) + 4 * (v == 70000 - 65536) + 8 * ((uq)200 > 100) + 16 * ((uw)-1 > 0); }\n' 'm103f:typedef int x __attribute__((mode(XX)));\nint main(void) { return 0; }\n' 'm103g:typedef float x __attribute__((mode(QI)));\nint main(void) { return 0; }\n' 'm103h:typedef int x __attribute__((mode(SF)));\nint main(void) { return 0; }\n' 'm103i:struct S { int a; };\ntypedef struct S x __attribute__((mode(QI)));\nint main(void) { return 0; }\n' 'm103j:typedef int x __attribute__((mode));\nint main(void) { return 0; }\n' 'm103k:#include <sys/types.h>\nint main(void) { return sizeof(register_t); }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; rm -f $n.x; echo "$n.c: $("$CICILI" $n.c -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in m103a m103b m103c m103d m103e m103f m103g m103h m103i m103j m103k; do rm -f $n.r; echo "$n.c: $(clang -w $n.c -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C: GCC's mode in the program's own header read preprocessed, built and run (1.6.103)" "$(printf '#ifndef MD103_H\n#define MD103_H\n#if defined(__STDC__) && __STDC__ > 0\ntypedef int i8 __attribute__((mode(QI)));\ntypedef int w8 __attribute__((__mode__(__word__)));\n#endif\n#endif\n' > md103.h; printf '#include "md103.h"\nint main(void) { return sizeof(i8) * 16 + sizeof(w8); }\n' > md103.c; rm -f md103.x; "$CICILI" md103.c -o md103.x 2>&1 | grep -m1 error:; ./md103.x; echo "exit $?")" "$(rm -f md103.r; clang -w md103.c -o md103.r 2>&1 | grep -m1 error:; ./md103.r; echo "exit $?")"
check "C: a function's name that a weak alias makes ambiguous, taken as a value at an initializer, an assignment, an argument and a return, after a header too, and before the pragma, after it in a global and as a local's name, in clang 23's words (1.6.103)" "$(for nb in 'v103a:int t1(void) { return 1; }\nint w1(void);\n#pragma weak w1 = t1\nint main(void) { int (*p)(void) = w1; return p(); }\n' 'v103b:int t1(void) { return 1; }\nint w1(void);\n#pragma weak w1 = t1\nint main(void) { int (*p)(void); p = w1; return p(); }\n' 'v103c:int t1(void) { return 1; }\nint w1(void);\n#pragma weak w1 = t1\nint call(int (*f)(void)) { return f(); }\nint main(void) { return call(w1); }\n' 'v103d:int t1(void) { return 1; }\nint w1(void);\n#pragma weak w1 = t1\ntypedef int (*F)(void);\nF get(void) { return w1; }\nint main(void) { return get()(); }\n' 'v103e:int t1(void) { return 1; }\nint w1(void);\n#pragma weak w1 = t1\nint main(void) { int (*w1)(void) = t1; int (*p)(void) = w1; return p(); }\n' 'v103f:int t1(void) { return 1; }\nint w1(void);\nint (*q)(void) = w1;\n#pragma weak w1 = t1\nint main(void) { int (*p)(void) = w1; return p() + q(); }\n' 'v103g:int t1(void) { return 1; }\nint w1(void);\nint main(void) { int (*p)(void) = w1; return p(); }\n#pragma weak w1 = t1\n' 'v103h:int t1(void) { return 1; }\nint w1(void);\n#pragma weak w1 = t1\n#include <stdio.h>\nint main(void) { int (*p)(void) = w1; return p(); }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; rm -f $n.x; echo "$n.c: $("$CICILI" $n.c -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in v103a v103b v103c v103d v103e v103f v103g v103h; do rm -f $n.r; echo "$n.c: $(clang -w $n.c -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C: the weak alias's ambiguous value built twice over the store, its words at each build (1.6.103)" "$(printf 'int t1(void) { return 1; }\nint w1(void);\n#pragma weak w1 = t1\nint main(void) { int (*p)(void) = w1; return p(); }\n' > wv103.c; for i in 1 2; do "$CICILI" -fsyntax-only wv103.c 2>&1 | grep -m1 error: | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/'; done)" "$(for i in 1 2; do clang -fsyntax-only wv103.c 2>&1 | grep -m1 error: | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/'; done)"
check "C++: GCC's init_priority over globals of three priorities and none, and beside a GCC constructor of a priority between them, their constructors in its order and their destructors after main in the reverse, built and run (1.6.103)" "$(for nb in 'i103a:int seq = 0;\nstruct A { A(int t) { seq = seq * 10 + t; } };\nA z(4);\nA c __attribute__((init_priority(300)))(3);\nA b __attribute__((init_priority(200)))(2);\nint main() { return seq; }\n' 'i103b:int seq = 0;\nstruct A { int v; A(int t) : v(t) { seq = seq * 10 + t; } ~A() { seq = seq * 10 + v; } };\nA b2 __attribute__((init_priority(200)))(5);\nA a __attribute__((__init_priority__(101)))(1);\nA b __attribute__((init_priority(200)))(2);\nint main() { return seq; }\n' 'i103c:int seq = 0;\nstruct A { A(int t) { seq = seq * 10 + t; } };\n__attribute__((constructor(150))) static void mid() { seq = seq * 10 + 5; }\nA b __attribute__((init_priority(200)))(2);\nA a __attribute__((init_priority(101)))(1);\nint main() { return seq; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; rm -f $n.x; echo "$n.cpp: $("${CICILI}++" $n.cpp -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in i103a i103b i103c; do rm -f $n.r; echo "$n.cpp: $(clang++ -w $n.cpp -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C: -isystem's, -iquote's and -idirafter's directories, apart and joined to the program's, each spelling, searched in clang's order (1.6.103)" "$(mkdir -p ia103 ib103; printf 'int v(void) { return 1; }\n' > ia103/h103.h; printf 'int v(void) { return 2; }\n' > ib103/h103.h; printf '#include <h103.h>\nint main(void) { return v(); }\n' > ih1.c; printf '#include "h103.h"\nint main(void) { return v(); }\n' > ih2.c; for a in "-isystem ib103 -I ia103" "-isystemib103" "-iquote ia103 -I ib103" "-iquote ia103" "-iquoteia103" "-idirafter ib103 -I ia103" "-idirafterib103"; do for f in ih1.c ih2.c; do rm -f ih.x; "$CICILI" $a $f -o ih.x > /dev/null 2>&1; if [ -x ih.x ]; then ./ih.x; echo "$a $f: $?"; else echo "$a $f: none"; fi; done; done)" "$(for a in "-isystem ib103 -I ia103" "-isystemib103" "-iquote ia103 -I ib103" "-iquote ia103" "-iquoteia103" "-idirafter ib103 -I ia103" "-idirafterib103"; do for f in ih1.c ih2.c; do rm -f ih.r; clang -w $a $f -o ih.r > /dev/null 2>&1; if [ -x ih.r ]; then ./ih.r; echo "$a $f: $?"; else echo "$a $f: none"; fi; done; done)"
check "C and C++: a library header's poison -- read raw, guarded, beside a definition, at a second build over the store, in C++ -- and a header that poisons a name the program does not use, in clang's words (1.6.103)" "$(mkdir -p ip103; printf '#pragma GCC poison bad\nint ok(void);\n' > ip103/ph.h; printf '#ifndef PH2\n#define PH2\n#pragma GCC poison bad\nint ok(void);\n#endif\n' > ip103/ph2.h; printf '#include <ph.h>\nint main(void) { int bad = 3; return bad; }\n' > pq1.c; printf '#include <ph2.h>\nint main(void) { int bad = 3; return bad; }\n' > pq2.c; printf '#include <ph.h>\n#define M bad\nint main(void) { return 0; }\n' > pq3.c; printf '#include <ph.h>\nint ok(void) { return 5; }\nint main(void) { return ok(); }\n' > pq4.c; cp pq1.c pq5.cpp; for f in pq1.c pq1.c pq2.c pq3.c pq4.c pq5.cpp; do case $f in *.cpp) X="${CICILI}++" ;; *) X="$CICILI" ;; esac; rm -f pq.x; echo "$f: $("$X" -Iip103 $f -o pq.x 2>&1 | grep -m1 error: | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x pq.x ] && { ./pq.x; echo " exit $?"; })"; done)" "$(for f in pq1.c pq1.c pq2.c pq3.c pq4.c pq5.cpp; do case $f in *.cpp) X=clang++ ;; *) X=clang ;; esac; rm -f pq.r; echo "$f: $($X -w -Iip103 $f -o pq.r 2>&1 | grep -m1 error: | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x pq.r ] && { ./pq.r; echo " exit $?"; })"; done)"
check "C: a poisoned name in a define's body, name and parameters, an ifdef, a defined, an undef and an if, in clang's words, and a skipped group's and a definition's before the pragma, built (1.6.103)" "$(for nb in 'd103a:#pragma GCC poison bad\n#define M bad\nint main(void) { return 0; }\n' 'd103b:#pragma GCC poison bad\n#ifdef bad\n#endif\nint main(void) { return 0; }\n' 'd103c:#pragma GCC poison bad\n#if defined(bad)\n#endif\nint main(void) { return 0; }\n' 'd103d:#pragma GCC poison bad\n#define bad 1\nint main(void) { return 0; }\n' 'd103e:#pragma GCC poison bad\n#undef bad\nint main(void) { return 0; }\n' 'd103f:#pragma GCC poison bad\n#define F(bad) 1\nint main(void) { return 0; }\n' 'd103g:#pragma GCC poison bad\n#if bad\n#endif\nint main(void) { return 0; }\n' 'd103h:#pragma GCC poison bad\n#if 0\n#define M bad\n#endif\n#pragma GCC poison bad\nint main(void) { return 3; }\n' 'd103i:#define M bad\n#pragma GCC poison bad\nint main(void) { int x = 4; return x; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; rm -f $n.x; echo "$n.c: $("$CICILI" $n.c -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in d103a d103b d103c d103d d103e d103f d103g d103h d103i; do rm -f $n.r; echo "$n.c: $(clang -w $n.c -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C: a loop that only a goto enters, its body breaking or continuing -- a while, a do and a for with no declaration, and new memory freed in each pass -- built and run (1.6.103)" "$(for nb in 'g103a:int main(int argc, char **argv) { int c = argc + 2, d = 0, n = 0; (void)argv; goto in; while (c) { in: n++; if (d) break; c--; } return n; }\n' 'g103b:int main(int argc, char **argv) { int c = argc + 2, n = 0; (void)argv; goto in; while (c) { in: n++; c--; if (n > 10) continue; } return n; }\n' 'g103c:int main(int argc, char **argv) { int c = argc + 2, n = 0; (void)argv; goto in; do { in: n++; if (n > 5) break; } while (--c); return n; }\n' 'g103d:int main(int argc, char **argv) { int c = argc + 5, n = 0, i = 0; (void)argv; goto in; for (i = 0; i < c; i++) { in: n++; if (n == 3) continue; if (n > 4) break; } return n * 10 + i; }\n' 'g103e:#include <stdlib.h>\nint main(int argc, char **argv) { int c = argc + 2, n = 0; (void)argv;\n  goto in;\n  while (c) { char *q; in: q = malloc(4); if (!q) break; free(q); n++; if (n > 9) break; c--; if (c == 1) continue; }\n  return n; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; rm -f $n.x; echo "$n.c: $("$CICILI" $n.c -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in g103a g103b g103c g103d g103e; do rm -f $n.r; echo "$n.c: $(clang -w $n.c -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C: an enumerator's value over a bit builtin -- a g form's signed and floating operand, a fixed form's pointer, a global's name, and the forms that fold -- in clang 23's words (1.6.103)" "$(for nb in 'e103a:enum { A = __builtin_popcountg(-1) };\nint main(void) { return A; }\n' 'e103b:enum { A = __builtin_clzg(1.5) };\nint main(void) { return A; }\n' 'e103c:enum { A = __builtin_ctzg(-3) };\nint main(void) { return A; }\n' 'e103d:enum { A = __builtin_popcount((int *)0) };\nint main(void) { return A; }\n' 'e103e:int g;\nenum { A = __builtin_ctzl(g) };\nint main(void) { return A; }\n' 'e103f:enum { A = __builtin_popcountg(7u), B = __builtin_ctzll(8) };\nint main(void) { return A * 10 + B; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; rm -f $n.x; echo "$n.c: $("$CICILI" $n.c -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in e103a e103b e103c e103d e103e e103f; do rm -f $n.r; echo "$n.c: $(clang -w $n.c -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C: #pragma pack's show, a pop of an empty stack and a push left at the end, in clang's warnings, and none under -w (1.6.103)" "$(printf '#pragma pack(show)\n#pragma pack(push, 2)\n#pragma pack(show)\nint main(void) { return 0; }\n' > pw1.c; printf '#pragma pack(push, 4)\nstruct S { char c; double d; };\n#pragma pack(pop)\n#pragma pack(pop)\n#pragma pack(show)\nint main(void) { return 0; }\n' > pw2.c; for f in pw1.c pw2.c; do "$CICILI" -fsyntax-only $f 2>&1 | grep 'warning:'; "$CICILI" -w -fsyntax-only $f 2>&1 | grep -c 'warning:'; done)" "$(for f in pw1.c pw2.c; do clang -fsyntax-only $f 2>&1 | grep 'warning:' | sed 's/:\([0-9]*\):[0-9]*: warning:/:\1: warning:/'; clang -w -fsyntax-only $f 2>&1 | grep -c 'warning:'; done)"
# A CLASS DEFINED BY A NAMESPACE'S AND A CLASS'S QUALIFIED NAME, AND THROUGH AN INLINE NAMESPACE, A NESTED CLASS'S FAULTS IN A NAMESPACE, A
# NESTED UNION, A MEMBER OF A NESTED CLASS'S TYPE, A MEMBER NAMED WHERE ITS ACCESS FORBIDS IT, A CLASS TEMPLATE'S NESTED CLASS'S MEMBERS
# DEFINED OUT OF CLASS, AN OWN HEADER'S ALIAS, AND #warning IN C++, AS CLANG HAS THEM (1.6.102; cpp_qual_defs/2, cpp_qd_match/2, cpp_qd_faults/3, cpp_qd_nested/2,
# cpp_nested_complete/2, cpp_check_access/4, cpp_mdef_nested_path/1, ir_hdr_alias/2, dr_pp_warnings/0)
check "C++: a class defined by a namespace's and a class's qualified name -- q::A::B, two namespaces deep, a member function through it, a union, one declared only behind a pointer --, through an inline namespace written or not, a nested class that a namespace's class declared not or defined, in a namespace too, and a member of a nested class's type, complete and declared only, in clang++'s words or built (1.6.102)" "$(for nb in 'k102a:namespace q { struct A { struct B; int a = 1; }; }\nstruct q::A::B { int x = 7; };\nint main() { q::A::B b; q::A a; return b.x * 10 + a.a; }\n' 'k102b:namespace q { inline namespace v1 { struct I; } }\nstruct q::I { int x = 4; };\nint main() { q::I i; return i.x; }\n' 'k102c:namespace q { inline namespace v1 { struct I; } }\nstruct q::v1::I { int x = 5; };\nint main() { q::I i; return i.x; }\n' 'k102d:namespace q { struct A { struct B; }; }\nstruct q::A::B { int f() const; int x = 3; };\nint q::A::B::f() const { return x * 2; }\nint main() { q::A::B b; return b.f(); }\n' 'k102e:namespace q { struct A { struct B; }; }\nstruct q::A::C { int x; };\nint main() { return 0; }\n' 'k102f:namespace q { struct A { struct B; }; struct A::C { int x; }; }\nint main() { return 0; }\n' 'k102g:namespace q { struct A { struct B { int y; }; }; struct A::B { int x; }; }\nint main() { return 0; }\n' 'k102h:namespace q { namespace r { struct A { struct B; }; } }\nstruct q::r::A::B { int x = 6; };\nint main() { q::r::A::B b; return b.x; }\n' 'k102i:namespace q { struct A { union U; }; }\nunion q::A::U { int i; float f; };\nint main() { q::A::U u; u.i = 3; return u.i; }\n' 'k102j:namespace q { struct A { union U; }; union A::U { int i; float f; }; }\nint main() { q::A::U u; u.i = 8; return u.i; }\n' 'k102k:struct A { struct B { int x = 2; }; };\nstruct M { A::B b; };\nint main() { M m; return m.b.x; }\n' 'k102l:namespace q { struct A { struct B { int x; }; union U { int i; }; }; }\nstruct M { q::A::B b; q::A::U u; };\nint main() { M m; m.b.x = 4; m.u.i = 5; return m.b.x * 10 + m.u.i; }\n' 'k102m:namespace q { struct A { struct B; }; }\nstruct q::A::B { int x = 2; };\nstruct M { q::A::B b; };\nint main() { M m; return m.b.x + (int)sizeof(q::A::B); }\n' 'k102n:namespace q { struct A { struct B; }; }\nstruct M { q::A::B b; };\nint main() { return 0; }\n' 'k102o:namespace q { struct A { struct B; int a = 1; }; }\nnamespace q { struct A::B { int x = 7; }; }\nstruct M { q::A::B b; };\nint main() { M m; return m.b.x; }\n' 'k102p:struct A { union U; };\nint main() { A::U *p = nullptr; return p != nullptr; }\n' 'k102q:namespace q { struct A { union U; }; }\nint main() { q::A::U *p = nullptr; return p != nullptr; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; rm -f $n.x; echo "$n.cpp: $("${CICILI}++" $n.cpp -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in k102a k102b k102c k102d k102e k102f k102g k102h k102i k102j k102k k102l k102m k102n k102o k102p k102q; do rm -f $n.r; echo "$n.cpp: $(clang++ -w $n.cpp -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C++: a member named where its access forbids it -- a data member, a member function, a protected one, a nested class, a member typedef, a namespace's class's, a static data member, a static function as a value, an enumerator in a return, a call, through a namespace, from another class, a nested class and a derived class -- in clang++'s words, and the members that a class's own code and a derived class name (1.6.102)" "$(for nb in 'a102a:class A { int x = 1; };\nint main() { A a; return a.x; }\n' 'a102b:class A { int f() { return 1; } };\nint main() { A a; return a.f(); }\n' 'a102c:struct A { protected: int x = 1; };\nint main() { A a; return a.x; }\n' 'a102d:class A { struct B { int x; }; };\nint main() { A::B b; b.x = 1; return b.x; }\n' 'a102e:namespace q { class A { int x = 1; }; }\nint main() { q::A a; return a.x; }\n' 'a102f:class A { static int s; };\nint A::s = 2;\nint main() { return A::s; }\n' 'a102g:class A { enum E { e1 }; };\nint main() { return A::e1; }\n' 'a102h:class A { typedef int T; };\nint main() { A::T t = 0; return t; }\n' 'a102i:class A { static int f() { return 4; } };\nint main() { int (*p)() = A::f; return p(); }\n' 'a102j:class A { enum E { e1 }; };\nint g(int x) { return x; }\nint main() { return g(A::e1); }\n' 'a102k:namespace n { class A { enum E { e1 }; }; }\nint main() { return n::A::e1; }\n' 'a102l:namespace q { class A { struct B; }; }\nstruct q::A::B { int x = 4; };\nint main() { q::A::B b; return b.x; }\n' 'a102m:class A { static int s; enum E { e1 = 3 }; static int f() { return 4; } public: static int g() { return s + e1 + A::s + A::e1 + f(); } };\nint A::s = 2;\nstruct D : A { };\nint main() { return A::g() + D::g(); }\n' 'a102n:class A { protected: static int s; };\nint A::s = 1;\nstruct D : A { static int get() { return A::s + D::s; } };\nint main() { return D::get(); }\n' 'a102o:namespace q { class A { struct B; public: int g(); }; }\nstruct q::A::B { int x = 4; };\nint q::A::g() { B b; return b.x; }\nint main() { q::A a; return a.g(); }\n' 'a102p:class A { enum E { e1 = 2 }; };\nstruct B { int f() { return A::e1; } };\nint main() { B b; return b.f(); }\n' 'a102q:class A { enum E { e1 = 2 }; friend struct B; };\nstruct B { int f() { return A::e1; } };\nint main() { B b; return b.f(); }\n' 'a102r:class A { enum E { e1 = 2 }; public: int g(); };\nint A::g() { return A::e1 + e1; }\nint main() { A a; return a.g(); }\n' 'a102s:struct O { class A { enum E { e1 = 2 }; }; int f() { return A::e1; } };\nint main() { O o; return o.f(); }\n' 'a102t:class A { enum E { e1 = 2 }; };\nstruct D : A { int f() { return A::e1; } };\nint main() { D d; return d.f(); }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; rm -f $n.x; echo "$n.cpp: $("${CICILI}++" $n.cpp -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in a102a a102b a102c a102d a102e a102f a102g a102h a102i a102j a102k a102l a102m a102n a102o a102p a102q a102r a102s a102t; do rm -f $n.r; echo "$n.cpp: $(clang++ -w $n.cpp -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C++: a class template's nested class's member function, constructor and destructor defined out of class, the nested class defined in it and out of it, built and run (1.6.102)" "$(for nb in 't102a:template <class T> struct A { struct B { T f() const; T x = 3; }; };\ntemplate <class T> T A<T>::B::f() const { return x + 1; }\nint main() { A<int>::B b; return b.f(); }\n' 't102b:template <class T> struct A { struct B; };\ntemplate <class T> struct A<T>::B { T f() const; T x = 3; };\ntemplate <class T> T A<T>::B::f() const { return x + 1; }\nint main() { A<int>::B b; return b.f(); }\n' 't102c:template <class T> struct A { struct B { B(T v); T get() const; ~B(); T x; }; };\ntemplate <class T> A<T>::B::B(T v) : x(v) {}\ntemplate <class T> T A<T>::B::get() const { return x * 2; }\nint d = 0;\ntemplate <class T> A<T>::B::~B() { d = 1; }\nint main() { int r; { A<int>::B b(5); r = b.get(); } return r + d; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; rm -f $n.x; echo "$n.cpp: $("${CICILI}++" $n.cpp -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in t102a t102b t102c; do rm -f $n.r; echo "$n.cpp: $(clang++ -w $n.cpp -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C: #pragma weak A = B and GCC's alias on a declaration in the program's own header, each the alias, and an object declared beside it, built and run (1.6.102)" "$(printf '#pragma weak w1 = t1\nint w1(void);\n' > wh102.h; printf 'int t1(void) { return 3; }\n#include "wh102.h"\nint main(void) { return w1(); }\n' > wa102.c; printf 'int t2(void);\nint a2(void) __attribute__((alias("t2")));\n' > ah102.h; printf 'int t2(void) { return 4; }\n#include "ah102.h"\nint main(void) { return a2(); }\n' > wb102.c; printf 'int g(void);\nint x, f(void) __attribute__((alias("g")));\n' > om102.h; printf 'int g(void) { return 6; }\n#include "om102.h"\nint main(void) { x = 1; return f() + x; }\n' > om102.c; for n in wa102 wb102 om102; do rm -f $n.x; "$CICILI" $n.c -o $n.x 2>&1 | grep -m1 error:; ./$n.x; echo "$n exit $?"; done)" "$(for n in wa102 wb102 om102; do rm -f $n.r; clang -w $n.c -o $n.r 2>&1 | grep -m1 error:; ./$n.r; echo "$n exit $?"; done)"
check "C++: #warning in clang++'s words, and -w says none (1.6.102)" "$(printf '#warning careful\nint main() { return 0; }\n' > wn102.cpp; "${CICILI}++" wn102.cpp -o wn102 2>&1 | head -1; "${CICILI}++" -w wn102.cpp -o wn102 2>&1 | head -1; echo done)" "$(clang++ wn102.cpp -o wn102.r 2>&1 | head -1 | sed 's/:\([0-9]*\):[0-9]*: warning:/:\1: warning:/'; clang++ -w wn102.cpp -o wn102.r 2>&1 | head -1; echo done)"
# A BLOCK'S STATEMENT THAT A TYPE'S BRACES, A NAME AND A LITERAL OR A TYPE'S NAME AND A LITERAL BEGIN, A CLASS DEFINED BY ITS QUALIFIED
# NAME IN ITS NAMESPACE OR ITS CLASS, A NESTED STRUCT DECLARED ONLY AND A NAMESPACE'S CLASS DEFINED AFTER A MEMBER, AS CLANG HAS THEM
# (1.6.101; dr_syn_rec_in/5, dr_syn_first_pair/3, cpp_qual_defs/2, cpp_qd_nested/2, cpp_nested_name/3, cpp_ns_def/2); AND A WEAK ALIAS'S
# NAME THAT A MEMBER, A PARAMETER OR A LOCAL NAMES, AND A CLASS TEMPLATE'S INSTANCE WHOSE BODY IS REFUSED, AS A CLASS'S BASE (1.6.101;
# ccl_weak_top/4, ccl_weak_amb/3, cpp_inst_fault_note/3, cpp_base_fault/1)
check "C++: a block's statement that a type's braces begin -- T{1 2};, after an if, a qualified one's, a template's -- and that a name and a literal or a type's name and a literal begin, x 2; and S 2;, in clang++'s words, and a label's block beside them (1.6.101)" "$(for nb in 's101a:struct T { int a, b; };\nint main() {\n  T{1 2};\n  return 0;\n}\n' 's101b:struct T { int a, b; };\nint main() {\n  int x = 0;\n  if (x) T{1 2};\n  return 0;\n}\n' 's101c:namespace n { struct T { int a, b; }; }\nint main() {\n  n::T{1 2};\n  return 0;\n}\n' 's101d:template <class U> struct V { U a, b; };\nint main() {\n  V<int>{1 2};\n  return 0;\n}\n' 's101e:struct T { int a, b; };\nint main() {\n  int k = 0;\n  l: {\n    int z = 1 2;\n  }\n  return k;\n}\n' 's101f:struct T { int a, b; };\nint f(T t) { return t.a; }\nint main() {\n  f(T{1, 2});\n  int x = 1;\n  x 2;\n  return 0;\n}\n' 's101g:int main() {\n  int x = 1;\n  x 2;\n  return 0;\n}\n' 's101h:struct S { int a; };\nint main() {\n  S 2;\n  return 0;\n}\n' 's101i:typedef int I;\nint main(void) {\n  I 2;\n  return 0;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; rm -f $n.x; echo "$n.cpp: $("${CICILI}++" $n.cpp -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in s101a s101b s101c s101d s101e s101f s101g s101h s101i; do rm -f $n.r; echo "$n.cpp: $(clang++ -w $n.cpp -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C: a block's statement that a name and a literal begin, x 2;, in an if's body too, and a typedef's name and a literal, I 2;, in clang's words (1.6.101)" "$(for nb in 'c101a:int main(void) {\n  int x = 1;\n  x 2;\n  return 0;\n}\n' 'c101b:int main(void) {\n  int x = 1;\n  if (x)\n    x 3;\n  return x;\n}\n' 'c101c:typedef int I;\nint main(void) {\n  I 2;\n  return 0;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; rm -f $n.x; echo "$n.c: $("$CICILI" $n.c -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in c101a c101b c101c; do rm -f $n.r; echo "$n.c: $(clang -w $n.c -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C++: a class defined by its qualified name -- in its namespace, a nested namespace's, a class's and a union's, and in its class, a nested class out of its class -- builds where the scope declared it, a nested struct declared only is a type of its holder, and one that the scope declared not or defined already and a namespace's class that a later namespace defines after a member are clang++'s words (1.6.101)" "$(for nb in 'q101a:namespace q { struct I; }\nstruct q::I { int a; };\nstruct M {\n  q::I i;\n};\nint main() { M m; m.i.a = 0; return m.i.a; }\n' 'q101b:namespace q { struct I; }\nstruct q::I { int a; };\nint main() { q::I i; i.a = 0; return i.a; }\n' 'q101c:namespace a { namespace b { class K; } }\nclass a::b::K { public: int v; int get() const { return v; } };\nint main() { a::b::K k; k.v = 3; return k.get() - 3; }\n' 'q101d:struct A { struct B; };\nstruct A::B { int x; };\nint main() { A::B b; b.x = 0; return b.x; }\n' 'q101e:class A {\n  struct B;\n  int k = 5;\npublic:\n  int get();\n};\nstruct A::B { int x; int twice() const { return 2 * x; } };\nint A::get() { B b; b.x = k; return b.twice(); }\nint main() { A a; return a.get() - 10; }\n' 'q101f:struct A { struct B; int v = 1; };\nstruct A::B { int x = 7; };\nint main() { A::B b; A a; return b.x - 7 + a.v - 1; }\n' 'q101g:struct A { struct B; };\nint main() { A::B *p = 0; return p ? 1 : 0; }\n' 'q101h:struct A { class B; };\nint main() { A::B *p = 0; return p ? 1 : 0; }\n' 'q101i:namespace q { int z; }\nstruct q::I { int a; };\nstruct M {\n  q::I i;\n};\nint main() { M m; m.i.a = 0; return m.i.a; }\n' 'q101j:namespace q { int z; }\nclass q::I { int a; };\nint main() { return 0; }\n' 'q101k:namespace q { int z; }\nunion q::U { int a; };\nint main() { return 0; }\n' 'q101l:namespace a { namespace b { struct K; } }\nstruct a::b::K { int v; };\nstruct a::b::L { int w; };\nint main() { return 0; }\n' 'q101m:struct A { int v; };\nstruct A::C { int x; };\nint main() { return 0; }\n' 'q101n:struct A { struct B { int y; }; };\nstruct A::B { int x; };\nint main() { return 0; }\n' 'q101o:namespace q { struct I { int a; }; }\nstruct q::I { int b; };\nint main() { return 0; }\n' 'q101p:namespace q { struct I; }\nstruct q::I { int a; };\nstruct q::I { int b; };\nint main() { return 0; }\n' 'q101q:namespace q { struct I; }\nstruct M {\n  q::I i;\n};\nnamespace q { struct I { int a; }; }\nint main() { return 0; }\n' 'q101r:struct I { int z; };\nnamespace q { struct I; }\nstruct M {\n  q::I i;\n};\nnamespace q { struct I { int a; }; }\nint main() { return 0; }\n' 'q101s:struct I { int z; };\nnamespace q { struct I; }\nstruct M {\n  q::I i;\n};\nint main() { return 0; }\n' 'q101t:struct I { int z; };\nnamespace q { struct I; }\nnamespace q { struct I { int a; }; }\nstruct M {\n  q::I i;\n};\nint main() { M m; m.i.a = 2; return m.i.a - 2; }\n' 'q101u:namespace q { struct I { int a; }; }\nstruct I;\nstruct M { q::I i; };\nint main() { M m; m.i.a = 0; return m.i.a; }\n' 'q101v:namespace q { struct I; }\nnamespace q { struct I { int a; }; }\nstruct M { q::I i; };\nint main() { M m; m.i.a = 0; return m.i.a; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; rm -f $n.x; echo "$n.cpp: $("${CICILI}++" $n.cpp -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in q101a q101b q101c q101d q101e q101f q101g q101h q101i q101j q101k q101l q101m q101n q101o q101p q101q q101r q101s q101t q101u q101v; do rm -f $n.r; echo "$n.cpp: $(clang++ -w $n.cpp -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C: a weak alias's name that a member or a parameter names before its #pragma weak, and a local of the name, an object and a pointer to a function, after it, which clang 23 takes, built and run (1.6.101)" "$(for nb in 'w101a:struct s { int w1; };\nint t1(void) { return 3; }\n#pragma weak w1 = t1\nint w1(void);\nint main(void) { return w1() - 3; }\n' 'w101b:int g(int w1);\nint t1(void) { return 3; }\n#pragma weak w1 = t1\nint w1(void);\nint main(void) { return w1() - 3; }\n' 'w101c:extern int v1;\nint t1v = 3;\n#pragma weak v1 = t1v\nint g(void) { int v1 = 4; return v1; }\nint main(void) { return g() - 4; }\n' 'w101d:int w1(void);\nint t1(void) { return 3; }\n#pragma weak w1 = t1\nint g(void) { int (*w1)(void) = t1; return w1(); }\nint main(void) { return g() - 3; }\n' 'w101e:int w1(void);\nint t1(void) { return 3; }\n#pragma weak w1 = t1\nint g(int w1) { return w1; }\nint main(void) { return g(3) - 3; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; rm -f $n.x; echo "$n.c: $("$CICILI" $n.c -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in w101a w101b w101c w101d w101e; do rm -f $n.r; echo "$n.c: $(clang -w $n.c -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C++: a class template's instance whose member is marked override or final where its base has no virtual of the name, as a class's base, a virtual base, a class template's base and beside a pure member, in clang++'s words at the member's line, and an instance over a base that has the virtual (1.6.101)" "$(for nb in 'i101a:struct P { int y; };\ntemplate <class B> struct T : B {\n  int z() override { return 1; }\n};\nstruct U : T<P> {};\nint main() { U u; return u.z() - 1; }\n' 'i101b:struct P { int y; };\ntemplate <class B, int K> struct T : B {\n  virtual int z() = 0;\n  int w() override { return K; }\n};\nstruct V : T<P, 2> { int z() override { return 1; } };\nint main() { V v; return v.z() - 1; }\n' 'i101c:struct P { int y; };\ntemplate <class B> struct T : B {\n  int z() override { return 1; }\n};\nstruct Q { int q; };\nstruct U : Q, virtual T<P> {};\nint main() { U u; return u.q; }\n' 'i101d:struct P { int y; };\ntemplate <class B> struct T : B {\n  int z() final { return 1; }\n};\ntemplate <class X> struct W : T<X> {};\nint main() { W<P> w; return w.z() - 1; }\n' 'i101e:struct P { virtual int z() { return 0; } virtual ~P() {} };\ntemplate <class B> struct T : B {\n  int z() override { return 7; }\n};\nstruct U : T<P> { int u = 1; };\nint main() { U u; P &p = u; return p.z() - 7 + u.u - 1; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; rm -f $n.x; echo "$n.cpp: $("${CICILI}++" $n.cpp -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in i101a i101b i101c i101d i101e; do rm -f $n.r; echo "$n.cpp: $(clang++ -w $n.cpp -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
# A MEMBER'S BOUND THAT CALLS A FUNCTION DECLARED WITH NO CONSTEXPR, A NAMESPACE'S CLASS DECLARED ONLY, A NAME IN A CHOOSE_EXPR, THE
# BRACES OF A LIST AFTER A TYPE'S NAME AND OF A TRAILING RESULT'S BODY, AND AN ARRAY'S ITEM ON A LATER LINE, AS CLANG HAS THEM
# (1.6.100; ccl_note_plain_decls/2, cpp_ns_fwds_note/1, dr_syn_choose_around/2, dr_syn_rec/3, dr_syn_rec_in/5, ccl_item_line_note/2,
# cpp_item_at/2, cpp_narrow_item/2, cpp_converts_implicitly/1)
check "C++: a member's bound that calls a function declared with no constexpr -- at file scope, in a block's class, a second declarator's; a constexpr one declared and defined builds -- and a member of a namespace's class declared only beside a complete class of its bare name -- a struct, a class, a nested namespace's, an array of a union; one that a later namespace defines and a pointer build -- in clang++'s words (1.6.100)" "$(for nb in 'm100a:int f();\nstruct S {\n  int a[f()];\n};\nint main() { return 0; }\n' 'm100b:int f();\nint main() {\n  struct S {\n    int a[f()];\n  };\n  return 0;\n}\n' 'm100c:int f(), g();\nstruct S {\n  int a[g()];\n};\nint main() { return 0; }\n' 'm100d:constexpr int f();\nconstexpr int f() { return 2; }\nstruct S {\n  int a[f()];\n};\nint main() { S s; s.a[1] = 3; return s.a[1] - 3; }\n' 'm100e:struct I { int z; };\nnamespace q { struct I; }\nstruct M {\n  q::I i;\n};\nint main() { return 0; }\n' 'm100f:struct I { int z; };\nnamespace q { class I; }\nstruct M {\n  q::I i;\n};\nint main() { return 0; }\n' 'm100g:struct I { int z; };\nnamespace p { namespace q { struct I; } }\nstruct M {\n  int a;\n  p::q::I i;\n};\nint main() { return 0; }\n' 'm100h:struct I { int z; };\nnamespace q { union I; }\nstruct M {\n  q::I i[2];\n};\nint main() { return 0; }\n' 'm100i:struct I { int z; };\nnamespace q { struct I; }\nnamespace q { struct I { int a; }; }\nstruct M {\n  q::I i;\n};\nint main() { M m; m.i.a = 2; return m.i.a - 2; }\n' 'm100j:struct I { int z; };\nnamespace q { struct I; }\nstruct M {\n  q::I *i;\n};\nint main() { M m; m.i = 0; return 0; }\n' 'm100k:namespace q { struct I; }\nnamespace q { struct I { int a; }; }\nstruct M { q::I i; };\nint main() { M m; m.i.a = 0; return m.i.a; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; rm -f $n.x; echo "$n.cpp: $("${CICILI}++" $n.cpp -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in m100a m100b m100c m100d m100e m100f m100g m100h m100i m100j m100k; do rm -f $n.r; echo "$n.cpp: $(clang++ -w $n.cpp -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C: an enumerator's value whose name stands in a __builtin_choose_expr on a later line is said at the builtin's line, in a parenthesis too and after a + -- one after the builtin's group and one in another builtin at the name's -- in clang's words (1.6.100)" "$(for nb in 'h100a:int g;\nenum E { A = 1,\n  B = __builtin_choose_expr(1,\n  g, 2) };\nint main(void) { return A; }\n' 'h100b:int g;\nenum E { A = 1,\n  B = __builtin_choose_expr(0, 1,\n  g) };\nint main(void) { return A; }\n' 'h100c:int g;\nenum E { A = 1,\n  B = 2 + __builtin_choose_expr(1,\n  (g), 2) };\nint main(void) { return A; }\n' 'h100d:int g;\nenum E { A = 1,\n  B = __builtin_choose_expr(1, 2, 3) +\n  g };\nint main(void) { return A; }\n' 'h100e:int g;\nenum E { A = 1,\n  B = __builtin_expect(\n  g, 1) };\nint main(void) { return A; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; rm -f $n.x; echo "$n.c: $("$CICILI" $n.c -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in h100a h100b h100c h100d h100e; do rm -f $n.r; echo "$n.c: $(clang -w $n.c -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C++: two values in a list's braces after a type's name that an = or a ( begins -- a template's, a qualified one's, a call's argument, a default member initializer, at file scope --, a later declarator's braces, a trailing result type's body, a lambda's and a function's, a lambda's body with no parameters, and a class's body after two or three bases and a template's two parameters, in clang++'s words (1.6.100)" "$(for nb in 'l100a:template <class T> struct V { T a, b; };\nint main() {\n  V<int> v = V<int>{1 2};\n  return v.a;\n}\n' 'l100b:struct T { int a, b; };\nint main() {\n  T x;\n  x = T{1 2};\n  return x.a;\n}\n' 'l100c:struct T { int a, b; };\nint g(T t) { return t.a; }\nint main() {\n  return g(T{1 2});\n}\n' 'l100d:template <class T> struct V { T a, b; };\nstruct S {\n  V<int> v = V<int>{1 2};\n};\nint main() { return 0; }\n' 'l100e:struct T { int a, b; };\nT t = T{1 2};\nint main() { return t.a; }\n' 'l100f:namespace n { struct T { int a, b; }; }\nint main() {\n  n::T x;\n  x = n::T{1 2};\n  return x.a;\n}\n' 'l100g:struct T { int a, b; };\nint main() {\n  auto f = []() -> T {\n    T a = {1, 2};\n    int k = 1 2;\n    return a;\n  };\n  return f().a;\n}\n' 'l100h:struct T { int a, b; };\nauto g() -> T {\n  T a = {1, 2};\n  int k = 1 2;\n  return a;\n}\nint main() { return g().a; }\n' 'l100i:struct T { int a, b; };\nint main() {\n  int x = 1;\n  T *p = 0;\n  auto f = [p]() -> const T & {\n    int k = 1 2;\n    return *p;\n  };\n  return x;\n}\n' 'l100j:int main() {\n  int a = 1, b{1 2};\n  return a;\n}\n' 'l100k:int a = 1, b{1 2};\nint main() { return a; }\n' 'l100l:struct S {\n  int a = 1, b{1 2};\n};\nint main() { return 0; }\n' 'l100m:enum E { P, Q };\nstruct T { int a, b; };\nint main() {\n  T x{1, 2}, y{3 4};\n  return x.a;\n}\n' 'l100n:struct A { int a; };\nstruct B { int b; };\nstruct X : A, B {\n  int x 2;\n};\nint main() { return 0; }\n' 'l100o:struct A { int a; };\nstruct B { int b; };\nstruct C { int c; };\nclass X : public A, protected B, C {\n  int x 2;\n};\nint main() { return 0; }\n' 'l100p:template <class T, class U> struct P {\n  T x 2;\n};\nint main() { return 0; }\n' 'l100q:struct A { int a; };\nstruct T : A {\n  int x 2;\n};\nint main() { return 0; }\n' 'l100r:int main() {\n  int x = 1;\n  auto f = [x] {\n    int k = 1 2;\n    return x;\n  };\n  return f();\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; rm -f $n.x; echo "$n.cpp: $("${CICILI}++" $n.cpp -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in l100a l100b l100c l100d l100e l100f l100g l100h l100i l100j l100k l100l l100m l100n l100o l100p l100q l100r; do rm -f $n.r; echo "$n.cpp: $(clang++ -w $n.cpp -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C++: an array's item on a later line than its declaration -- a class's value for an int, an int for a pointer, a double that narrows, braced and plain, a global's, a local's and a member's, a call's value of a class -- said at the item's line, and braced scalar items that narrow nothing and a call's item build; a class's value whose conversions are each explicit or to a class, for an item and a scalar global, and ones that convert implicitly, a base's, beside a class's and to a reference, build -- in clang++'s words (1.6.100)" "$(for nb in 'i100a:struct P { int a; };\nP p;\nint g[] = { 1,\n  p };\nint main() { return g[0]; }\n' 'i100b:int x;\nint *g[] = { 0,\n  x };\nint main() { return 0; }\n' 'i100c:struct P { int a; };\nP p;\nint g[3] = { 1,\n  2,\n  p };\nint main() { return g[0]; }\n' 'i100d:struct P { int a; };\nP p;\nint h = 0;\nint g[] = { p,\n  2 };\nint main() { return g[0]; }\n' 'i100e:int x;\nint *g[3] = { 0,\n  0,\n  x };\nint main() { return 0; }\n' 'i100f:int main() {\n  double d = 1.5;\n  int a[] = { 1,\n    2,\n    {d} };\n  return a[0];\n}\n' 'i100g:int x;\nint main() {\n  int *a[] = { 0,\n    x };\n  return 0;\n}\n' 'i100h:int main() {\n  double d = 1.5;\n  int a[] = { 1,\n    d };\n  return a[0];\n}\n' 'i100i:struct P { int x; };\nint main() {\n  double d = 1.5;\n  P p = { {d} };\n  return p.x;\n}\n' 'i100j:int f();\nint g[] = { 1,\n  f() };\nint f() { return 7; }\nint main() { return g[1] - 7; }\n' 'i100k:int main() {\n  int a[] = { 1, {2} };\n  long b[] = { {3}, 4 };\n  double c[] = { {1}, 2.5 };\n  return a[1] + (int)b[0] + (int)c[0] - 6;\n}\n' 'i100l:struct P { explicit operator int() const { return 1; } };\nP p;\nint g[] = { 1,\n  p };\nint main() { return g[0]; }\n' 'i100m:struct P { explicit operator int() const { return 1; } };\nP p;\nint g = p;\nint main() { return g; }\n' 'i100n:struct Q { int a; };\nstruct P { operator Q() const { return Q{1}; } };\nP p;\nint g[] = { 1,\n  p };\nint main() { return g[0]; }\n' 'i100o:struct P { operator int() const { return 4; } };\nP p;\nint g[] = { 1,\n  p };\nint main() { return g[1] - 4; }\n' 'i100p:struct B { operator int() const { return 3; } };\nstruct P : B { explicit operator long() const { return 1; } };\nP p;\nint g[] = { 1,\n  p };\nint main() { return g[1] - 3; }\n' 'i100q:struct Q { int a; };\nstruct P { operator Q() const { return Q{1}; } operator int() const { return 5; } };\nP p;\nint g[] = { 1,\n  p };\nint main() { return g[1] - 5; }\n' 'i100r:struct P { operator const int &() const { static int v = 6; return v; } };\nP p;\nint g[] = { 1,\n  p };\nint main() { return g[1] - 6; }\n' 'i100s:struct P { int a; };\nP mk() { return P{1}; }\nint gv = 3;\nint t[2] = { gv,\n  mk() };\nint main() { return t[0]; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; rm -f $n.x; echo "$n.cpp: $("${CICILI}++" $n.cpp -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in i100a i100b i100c i100d i100e i100f i100g i100h i100i i100j i100k i100l i100m i100n i100o i100p i100q i100r i100s; do rm -f $n.r; echo "$n.cpp: $(clang++ -w $n.cpp -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
# THE STOPPED READ'S TESTS THAT NO CHECK TOLD APART (1.6.99; the record of twenty-one tests of 1.6.92 to 1.6.95): a user-defined
# literal and two joined strings in a sure list and a parenthesis, a lambda's typed body after `-> I {', a nested namespace's `}',
# C's `!(' and `~(', an initializer's two values before a later call, a while after a do-while before a lexical stop, the walk's
# enumerators of the file and of a builtin's value, and C++'s enumerator that a macro makes; each against clang's words
check "C++: the stopped read beside user-defined literals, joined strings, a lambda's typed body and a nested namespace -- a sure list's 1_x and two joined strings, a call's f(1_x), a statement's 1_x and 2h, -> I { and I a, int f(; after namespace b { }, at file scope, in a block and in a class's body -- in clang++'s words (1.6.99)" "$(for nb in 'u99a:int main() {\n  const char *a[] = { "x"\n    "y", "z" };\n  int k = 1 2;\n  return 0;\n}\n' 'u99b:int operator""_x(unsigned long long v) { return (int)v; }\nint main() {\n  int a[] = { 1_x, 2 };\n  int k = 1 2;\n  return a[0];\n}\n' 'u99c:int operator""_x(unsigned long long v) { return (int)v; }\nint f(int v) { return v; }\nint main() {\n  int a = f(1_x);\n  int k = 1 2;\n  return a;\n}\n' 'u99d:int operator""_x(unsigned long long v) { return (int)v; }\nint main() {\n  int a = 1_x;\n  int k = 1 2;\n  return a;\n}\n' 'u99e:int operator""h(unsigned long long v) { return (int)v; }\nint main() {\n  int a = 2h;\n  int k = 1 2;\n  return a;\n}\n' 'u99f:typedef int I;\nint main() {\n  auto f = []() -> I {\n    I a = 1;\n    return a;\n  };\n  int k = 1 2;\n  return f();\n}\n' 'u99g:namespace a {\n  namespace b { }\n  int f(;\n}\nint main() { return 0; }\n' 'u99h:int f(;\nint main() { return 0; }\n' 'u99i:int main() {\n  int f(;\n  return 0;\n}\n' 'u99j:struct S {\n  int g() { return 1; }\n  int h(;\n};\nint main() { return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; rm -f $n.x; echo "$n.cpp: $("${CICILI}++" $n.cpp -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in u99a u99b u99c u99d u99e u99f u99g u99h u99i u99j; do rm -f $n.r; echo "$n.cpp: $(clang++ -w $n.cpp -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C: the stopped read beside C's groups, an initializer's two values, a do-while and enumerators -- !(1) 2 and ~(1) 2, int a = 1 2, b = g(1) 3;, while (x) @ after a do-while and a while's body after it, x @, (x) @ and a while's, if (x) @, a do's own while (x) @, int f(;, an earlier enumeration's name, a builtin in an enumerator's value, its operand on a later line too, an offsetof's -- in clang's words (1.6.99)" "$(for nb in 'c99a:int x = !(1) 2;\nint main(void) { return 0; }\n' 'c99b:int y = ~(1) 2;\nint main(void) { return 0; }\n' 'c99c:int g(int);\nint a = 1 2, b = g(1) 3;\nint main(void) { return 0; }\n' 'c99d:int main(void) {\n  int x = 1;\n  do x--; while (x);\n  while (x) @\n  return x;\n}\n' 'c99e:int main(void) {\n  int x = 1;\n  if (x) @\n  return x;\n}\n' 'c99f:int main(void) {\n  int x = 1;\n  do x--; while (x) @\n  return x;\n}\n' 'c99g:int f(;\nint main(void) { return 0; }\n' 'c99h:enum F { Q = 1 };\nint g;\nenum E { A = Q +\n  g };\nint main(void) { return A; }\n' 'c99i:enum F { Q = 1, R };\nint g;\nenum E { A = R +\n  g, B };\nint main(void) { return A; }\n' 'c99j:int g;\nenum E { A = 1,\n  B = __builtin_popcount(g) };\nint main(void) { return A; }\n' 'c99k:struct S { int a, b; };\nint g;\nenum E { A = __builtin_offsetof(struct S, b),\n  B = g };\nint main(void) { return A; }\n' 'c99l:int g;\nenum E { A = __builtin_popcount(3),\n  B = g };\nint main(void) { return A; }\n' 'c99m:int g;\nenum E { A = sizeof(int) + __builtin_constant_p(g),\n  B = g };\nint main(void) { return A; }\n' 'c99n:#include <stddef.h>\nstruct S { int a, b; };\nint g;\nenum E { A = offsetof(struct S, b),\n  B = g };\nint main(void) { return A; }\n' 'c99o:int g;\nenum E { A = 1,\n  B = __builtin_popcount(\n  g) };\nint main(void) { return A; }\n' 'c99p:int g;\nenum E { A = 1,\n  B = __builtin_popcount(1) +\n  g };\nint main(void) { return A; }\n' 'c99q:int main(void) {\n  int x = 1;\n  do x--; while (x);\n  while (x) x @\n  return x;\n}\n' 'c99r:int main(void) {\n  int x = 1;\n  do x--; while (x);\n  while (x) (x) @\n  return x;\n}\n' 'c99s:int main(void) {\n  int x = 1;\n  do x--; while (x);\n  while (x) while (x) x @\n  return x;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; rm -f $n.x; echo "$n.c: $("$CICILI" $n.c -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in c99a c99b c99c c99d c99e c99f c99g c99h c99i c99j c99k c99l c99m c99n c99o c99p c99q c99r c99s; do rm -f $n.r; echo "$n.c: $(clang -w $n.c -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C++: an enumerator's value that does not fold, its name written plain, through a macro's parenthesis and made whole by a macro, at its value's line in clang++'s words (1.6.99)" "$(for nb in 'n99a:int seed();\nenum Bad { A = 1,\n  B = seed(), C };\nint main() { return C; }\n' 'n99b:#define NM(x) x\nint seed();\nenum Bad { A = 1,\n  NM(B) = seed(), C };\nint main() { return C; }\n' 'n99c:#define E2 B = seed()\nint seed();\nenum Bad { A = 1, E2, C };\nint main() { return C; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; rm -f $n.x; echo "$n.cpp: $("${CICILI}++" $n.cpp -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in n99a n99b n99c; do rm -f $n.r; echo "$n.cpp: $(clang++ -w $n.cpp -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
# A CLASS TEMPLATE'S INSTANCE'S MEMBER SPECIFIERS, ASKED AS A CLASS'S ARE (1.6.98; cpp_member_specs_check/4 in cpp_instance_body_/4,
# cpp_assert_through/1): `int z() override' in a template made over a base with no virtual `z' was `not lowered yet: typedef('T.P')'
check "C++: a class template's instance whose member is marked override, final or pure where its base has no virtual of the name, in clang++'s words at the member's line, and the instances beside them that clang++ takes (1.6.98)" "$(for nb in 'ts98a:struct P { int y; };\ntemplate <class B> struct T : B {\n  int z() override { return 1; }\n};\nint main() { T<P> t; return t.z() - 1; }\n' 'ts98b:struct P { int y; };\ntemplate <class B> struct T : B {\n  virtual int z() final { return 1; }\n  int w() final { return 2; }\n};\nint main() { T<P> t; return t.z() - 1; }\n' 'ts98c:struct P { int y; };\ntemplate <class B> struct T : B {\n  virtual int z() override { return 1; }\n};\nint main() { T<P> t; return t.z() - 1; }\n' 'ts98d:struct P { virtual int z() { return 0; } virtual ~P() {} };\ntemplate <class B> struct T : B {\n  int z() override { return 7; }\n};\nint main() { T<P> t; P &p = t; return p.z() - 7; }\n' 'ts98e:struct P { virtual int z() { return 0; } virtual ~P() {} };\nstruct Q { int y; };\ntemplate <class B> struct T : B {\n  int z() override { return 7; }\n};\nint main() { T<P> t; T<Q> u; return t.z() - 7; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; rm -f $n.x; echo "$n.cpp: $("${CICILI}++" $n.cpp -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && ./$n.x; [ -x $n.x ] && echo " exit $?")"; done)" "$(for n in ts98a ts98b ts98c ts98d ts98e; do rm -f $n.r; echo "$n.cpp: $(clang++ -w $n.cpp -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && ./$n.r; [ -x $n.r ] && echo " exit $?")"; done)"

# A QUALIFIED ELABORATED NAME KEEPS ITS KEY, A WEAK ALIAS THAT THE FILE NAMED BEFORE ITS PRAGMA IS AMBIGUOUS, A CLASS'S VALUE FOR A
# SCALAR GLOBAL, A LITERAL OPERATOR TEMPLATE BY ITS NAME, A MEMBER OF ITS OWN TYPE THROUGH A TYPEDEF, A REFERENCE MEMBER'S EMPTY
# INITIALIZER AND A COROUTINE'S DECLARATOR LINE, AS CLANG HAS THEM (1.6.98; cpp_type/2, ccl_weak_amb/3, cpp_dyn_init_fits/2,
# ccl_primary_//3, cpp_self_alias_of/3, cpp_ref_empty_words/5, ccl_fn_line_note/2)
check "C++: an elaborated name with a scope keeps its key in clang++'s words -- a local's, a parameter's, a global's, a g form's operand -- and the scoped records beside them build (1.6.98)" "$(for nb in 'e98a:namespace n { struct S { int a; }; }\nint main() {\n  struct n::S s = {1};\n  return __builtin_popcount(s);\n}\n' 'e98b:namespace n { struct S { int a; }; }\nint f(struct n::S s) {\n  return __builtin_popcount(s);\n}\nint main() { return 0; }\n' 'e98c:namespace n { struct S { int a; }; }\nstruct n::S g = {1};\nint main() {\n  return __builtin_popcount(g);\n}\n' 'e98d:namespace n { struct S { int a; }; }\nint main() {\n  struct n::S s = {1};\n  return __builtin_clzg(s);\n}\n' 'e98e:namespace n { struct S { int a; }; class C { public: int c = 5; C() {} }; }\nstruct n::S g = {3};\nint main() { struct n::S s = g; class n::C c; return s.a + c.c - 8; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; rm -f $n.x; echo "$n.cpp: $("${CICILI}++" $n.cpp -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in e98a e98b e98c e98d e98e; do rm -f $n.r; echo "$n.cpp: $(clang++ -w $n.cpp -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "a weak alias whose name the file's scope names before its #pragma weak is ambiguous after it, a call's and an object's, in clang 23's words, and the aliases that it takes -- the pragma before the declaration, a use before the pragma, a local of the name, a block's declaration (1.6.98)" "$(for nb in 'w98a:int w1(int);\nint t1(int x) { return x; }\n#pragma weak w1 = t1\nint main(void) { return w1(3) - 3; }\n' 'w98b:extern int v1;\nint t1v = 3;\n#pragma weak v1 = t1v\nint main(void) { return v1 - 3; }\n' 'w98c:int w1(void);\nint t1(void) { return 3; }\n#pragma weak w1 = t1\nint main(void) { return (w1)() - 3; }\n' 'w98d:int w1(void);\nint t1(void) { return 3; }\n#pragma weak w1 = t1\nint w1(void);\nint main(void) { return w1() - 3; }\n' 'w98e:int t1(void) { return 3; }\n#pragma weak w1 = t1\nint w1(void);\nint main(void) { return w1() - 3; }\n' 'w98f:int w1(void);\nint main(void) { return w1() - 3; }\nint t1(void) { return 3; }\n#pragma weak w1 = t1\n' 'w98g:int w1(void);\nint t1(void) { return 3; }\n#pragma weak w1 = t1\nint g(void) { int w1 = 4; return w1; }\nint main(void) { return g() - 4; }\n' 'w98h:void f(void) { int w1(void); }\nint t1(void) { return 3; }\n#pragma weak w1 = t1\nint main(void) { return w1() - 3; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; rm -f $n.x; echo "$n.c: $("$CICILI" $n.c -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in w98a w98b w98c w98d w98e w98f w98g w98h; do rm -f $n.r; echo "$n.c: $(clang -w $n.c -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C++: a class's value for a scalar global or a scalar element that the run time initializes is clang++'s no viable conversion -- a global, an array's item, a pointer, a static member's definition -- and a class that converts builds (1.6.98)" "$(for nb in 'g98a:struct P { int a; };\nP p;\nint g = p;\nint main() { return g; }\n' 'g98b:struct P { int a; };\nP p;\nint g[] = {1, p};\nint main() { return g[0] - 1; }\n' 'g98c:struct P { int a; };\nP p;\nint *g = p;\nint main() { return 0; }\n' 'g98d:struct P { int a; };\nP p;\nstruct S { static int s; };\nint S::s = p;\nint main() { return 0; }\n' 'g98e:struct P { int a; operator int() const { return a + 1; } };\nP p = {4};\nint g = p;\nint h[] = {1, p};\nint main() { return g + h[1] - 10; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; rm -f $n.x; echo "$n.cpp: $("${CICILI}++" $n.cpp -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in g98a g98b g98c g98d g98e; do rm -f $n.r; echo "$n.cpp: $(clang++ -w $n.cpp -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C++: a literal operator template called by its name with its arguments written builds, beside its call by a literal (1.6.98)" "$(for nb in 'o98a:template <char... C> int operator""_t() { return sizeof...(C); }\nint main() { return operator""_t<(char)49, (char)50>() - 2; }\n' 'o98b:template <char... C> int operator""_t() { return sizeof...(C); }\nint main() { return operator""_t<(char)57>() + 12_t - 3; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; rm -f $n.x; echo "$n.cpp: $("${CICILI}++" $n.cpp -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in o98a o98b; do rm -f $n.r; echo "$n.cpp: $(clang++ -w $n.cpp -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C++: a member of its own record's type through a typedef or an alias of the record -- the file's, the class's own, a namespace's, a chain of two, an array's -- is clang++'s field has incomplete type with its aka, and a pointer through one builds (1.6.98)" "$(for nb in 't98a:struct S;\ntypedef S T;\nstruct S {\n  int a;\n  T s;\n};\nint main() { return 0; }\n' 't98b:struct S {\n  typedef S Me;\n  int a;\n  Me m;\n};\nint main() { return 0; }\n' 't98c:struct S;\nusing U = S;\nstruct S {\n  U u[2];\n};\nint main() { return 0; }\n' 't98d:namespace n {\nstruct S;\ntypedef S T;\nstruct S {\n  T s;\n};\n}\nint main() { return 0; }\n' 't98e:struct S;\ntypedef S T;\ntypedef T V;\nstruct S {\n  V v;\n};\nint main() { return 0; }\n' 't98f:struct S;\ntypedef S *P;\nstruct S {\n  P p;\n  int a;\n};\nint main() { S s = {0, 3}; return s.a - 3; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; rm -f $n.x; echo "$n.cpp: $("${CICILI}++" $n.cpp -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in t98a t98b t98c t98d t98e t98f; do rm -f $n.r; echo "$n.cpp: $(clang++ -w $n.cpp -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C++: a reference member's empty initializer -- c() over a const, a non-const, an rvalue reference and a class's, c{} over each -- is clang++'s words, and the plain members' empty ones build (1.6.98)" "$(for nb in 'r98a:struct Q {\n  const int &c;\n  Q() : c{} {}\n};\nint main() { Q q; return 0; }\n' 'r98b:struct Q {\n  const int &c;\n  Q() : c() {}\n};\nint main() { Q q; return 0; }\n' 'r98c:struct Q {\n  int &c;\n  Q() : c{} {}\n};\nint main() { Q q; return 0; }\n' 'r98d:struct Q {\n  int &c;\n  Q() : c() {}\n};\nint main() { Q q; return 0; }\n' 'r98e:struct Q {\n  int &&c;\n  Q() : c() {}\n};\nint main() { Q q; return 0; }\n' 'r98f:struct S { int a; };\nstruct Q {\n  const S &c;\n  Q() : c() {}\n};\nint main() { Q q; return 0; }\n' 'r98g:struct Q {\n  int c;\n  Q() : c{} {}\n};\nstruct R {\n  const int &d;\n  int e;\n  R(const int &x) : d(x), e() {}\n};\nint main() { Q q; int k = 4; R r(k); return q.c + r.e + r.d - 4; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; rm -f $n.x; echo "$n.cpp: $("${CICILI}++" $n.cpp -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in r98a r98b r98c r98d r98e r98f r98g; do rm -f $n.r; echo "$n.cpp: $(clang++ -w $n.cpp -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
check "C++20: a coroutine's promise's missing member is said at its declarator's line, the name on the line after its result's type and on the type's own line (1.6.98)" "$(for nb in 'c98a:#include <coroutine>\nstruct Task { struct promise_type { }; };\nTask\ncount() { co_return; }\nint main() { return 0; }\n' 'c98b:#include <coroutine>\nstruct Task { struct promise_type { }; };\nTask count()\n{\n  co_return;\n}\nint main() { return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; rm -f $n.x; echo "$n.cpp: $("${CICILI}++" -std=c++20 $n.cpp -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && { ./$n.x; echo " exit $?"; })"; done)" "$(for n in c98a c98b; do rm -f $n.r; echo "$n.cpp: $(clang++ -std=c++20 -w $n.cpp -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && { ./$n.r; echo " exit $?"; })"; done)"
# AN INTEGER NARROWER THAN A POINTER WIDENED BY ITS SIGN, LOOPS THAT A GOTO ENTERS, AND A BIT-FIELD'S BRACED NARROWING, AS CLANG HAS
# THEM (1.6.97; ir_convert/6, ck_loop_label/1, cpp_bitfield_width/2): `(void *)-1' was 0xffffffff, a goto into a loop's body
# `not_checked', and a bit-field whose width the target holds a narrowing
check "an integer narrower than a pointer is widened by its sign before it is one, in C and C++, a signed char's, a short's, an int's, an unsigned's, an unsigned short's, an unsigned char's and a long's, as clang 23's values (1.6.97)" "$(printf '#include <stdio.h>\n#include <stdint.h>\nint main(void) { signed char c = -1; short s = -2; int i = -3; unsigned u = -4; unsigned short us = -5; unsigned char b = 255; long l = -6;\n  void *ps[] = {(void *)c, (void *)s, (void *)i, (void *)u, (void *)us, (void *)b, (void *)l};\n  for (int k = 0; k < 7; k++) printf("%%lx ", (unsigned long)(uintptr_t)ps[k]);\n  printf("%%d\\n", (void *)i == (void *)(long)i);\n  return 0;\n}\n' > ip97.c; cp ip97.c ip97.cpp; "$CICILI" ip97.c -o ip97a && ./ip97a; "${CICILI}++" ip97.cpp -o ip97b && ./ip97b)" "$(clang -w ip97.c -o ip97r && ./ip97r; clang++ -w ip97.cpp -o ip97s && ./ip97s)"
check "a loop whose body holds a label that a goto reaches from before it -- a while's, a for's, a do's, in C and C++ -- builds, as clang 23 builds it (1.6.97)" "$(for nb in 'gl97a:int main(void) { int c = 3, n = 0; goto in; while (c) { in: n++; c--; } return n - 3; }\n' 'gl97b:int main(void) { int c = 3, n = 0; goto in; for (; c; c--) { in: n++; } return n - 3; }\n' 'gl97c:int main(void) { int c = 3, n = 0; goto in; do { in: n++; c--; } while (c); return n - 3; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; cp $n.c $n.cpp; "$CICILI" $n.c -o $n.x 2>&1 | grep -m1 error; ./$n.x; echo "$n.c: $?"; "${CICILI}++" $n.cpp -o $n.y 2>&1 | grep -m1 error; ./$n.y; echo "$n.cpp: $?"; done)" "$(for n in gl97a gl97b gl97c; do clang -w $n.c -o $n.r; ./$n.r; echo "$n.c: $?"; clang++ -w $n.cpp -o $n.s; ./$n.s; echo "$n.cpp: $?"; done)"
check "C++: a bit-field whose width the target holds narrows not in a braced list, through an object and a pointer, and one whose width the target does not hold, and an unsigned one into a signed char of its width, narrow in clang++'s words (1.6.97)" "$(for nb in 'bn97a:struct B { int x : 4; unsigned y : 7; };\nint main() { B b{3, 100}; signed char c{b.x}; unsigned char d{b.y}; signed char e{b.y}; return c + d + e - 203; }\n' 'bn97b:struct B { int x : 4; int z : 12; };\nint main() { B b{3, 2}; signed char c{b.z}; return c; }\n' 'bn97c:struct B { unsigned y : 8; };\nint main() { B b{200}; B *p = &b; signed char e{p->y}; return e; }\n' 'bn97d:struct B { int x : 9; };\nint main() { B b{3}; B *p = &b; short s{p->x}; signed char c{b.x}; return s + c; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; echo "$n.cpp: $("${CICILI}++" -fsyntax-only $n.cpp 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')"; done)" "$(for n in bn97a bn97b bn97c bn97d; do echo "$n.cpp: $(clang++ -fsyntax-only $n.cpp 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')"; done)"
check "C++: C's words as clang++ reads them -- _Generic over an int, a long and a double builds, _Bool as a variable's and a member's type and C23's decimal types are refused in its words (1.6.97)" "$(for nb in 'cw97a:int main() { long x = 2; return _Generic(1, int: 0, default: 3) + _Generic(x, long: 0, int: 1, default: 3) + _Generic(1.0, double: 0, default: 3); }\n' 'cw97b:_Bool b = 1;\nint main() { return 0; }\n' 'cw97c:struct S {\n  int a;\n  _Bool f;\n};\nint main() { return 0; }\n' 'cw97d:_Decimal32 d;\nint main() { return 0; }\n' 'cw97e:int main() {\n  _Decimal64 g = 1;\n  return 0;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; echo "$n.cpp: $("${CICILI}++" $n.cpp -o $n.x 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\): error:/\1: error:/')$([ -x $n.x ] && ./$n.x; [ -x $n.x ] && echo " exit $?")"; done)" "$(for n in cw97a cw97b cw97c cw97d cw97e; do echo "$n.cpp: $(clang++ -w $n.cpp -o $n.r 2>&1 | grep -m1 'error:' | sed 's/^[^:]*:\([0-9]*\):[0-9]*: error:/\1: error:/')$([ -x $n.r ] && ./$n.r; [ -x $n.r ] && echo " exit $?")"; done)"

# GNU'S __float128, GCC'S #pragma weak OF A NAME THAT THE UNIT DOES NOT DECLARE, A `__builtin_' NAME THAT CLANG DOES NOT KNOW AND
# CLANG'S CPU BUILTINS (1.6.96; ccl_float128_spec_check/1, ccl_weak_orphans/2, ir_cpu_supports/3): each was `unknown type name',
# no alias, `call to undeclared function', where clang 23 lays an fp128, emits the alias, says `use of unknown builtin' and reads
# the C runtime's tables; held to clang's words, its IR and its outputs
cq_words() { sed 's/^\([^:]*\):\([0-9]*\):[0-9]*: error:/\1:\2: error:/' | grep ': error:' | sed 's/ \[-W[^]]*\]$//'; }
check "__float128 is x86-64 Linux's alone, refused elsewhere in clang's words, and its macros are that machine's, as clang 23 has them (1.6.96)" "$(printf '__float128 f = 1.5;\nint main(void) { return (int)f - 1; }\n' > q96.c; printf '__FLOAT128__ __SIZEOF_FLOAT128__\n' > q96m.c; for tg in aarch64-linux-gnu arm64-apple-macos x86_64-apple-macos x86_64-linux-gnu; do echo "[$tg] $("$CICILI" --target=$tg -fsyntax-only q96.c 2>&1 | cq_words | tr '\n' '|') $("$CICILI" --target=$tg -E q96m.c 2>/dev/null | grep -v '^#' | grep . | tr '\n' ' ')"; done)" "$(for tg in aarch64-linux-gnu arm64-apple-macos x86_64-apple-macos x86_64-linux-gnu; do echo "[$tg] $(clang --target=$tg -fsyntax-only q96.c 2>&1 | cq_words | tr '\n' '|') $(clang --target=$tg -E q96m.c 2>/dev/null | grep -v '^#' | grep . | tr '\n' ' ')"; done)"
check "__float128 crosses a call to clang's code both ways on x86-64 Linux, by value, in records of one, two and three words, past the registers and through an ellipsis, as clang has it (1.6.96)" "$(case "$(uname -s)-$(uname -m)" in Linux-x86_64)
  printf 'typedef struct { __float128 v; } Q1;\ntypedef struct { char c; __float128 v; } Q2;\ntypedef struct { double d; __float128 v; } Q3;\n__float128 qh_add(__float128 a, __float128 b);\nQ1 qh_one(Q1 a, int k);\nQ2 qh_two(Q2 a);\ndouble qh_three(Q3 a, double x, __float128 y, int i1, int i2, int i3, int i4, int i5, int i6, __float128 z);\n__float128 qh_var(int n, ...);\n' > q96.h
  printf '#include <stdarg.h>\n#include "q96.h"\n__float128 qh_add(__float128 a, __float128 b) { return a + b; }\nQ1 qh_one(Q1 a, int k) { a.v *= k; return a; }\nQ2 qh_two(Q2 a) { a.c++; a.v = -a.v; return a; }\ndouble qh_three(Q3 a, double x, __float128 y, int i1, int i2, int i3, int i4, int i5, int i6, __float128 z) { return (double)(a.d + a.v + x + y + z) + i1 + i2 + i3 + i4 + i5 + i6; }\n__float128 qh_var(int n, ...) { va_list ap; va_start(ap, n); __float128 s = 0; for (int i = 0; i < n; i++) s += va_arg(ap, __float128); va_end(ap); return s; }\n' > q96h.c
  printf '#include <stdio.h>\n#include "q96.h"\nint main(void) {\n  Q1 a = {1.5Q}; Q2 b = {97, 2.25Q}; Q3 c = {0.5, 0.25Q};\n  Q1 r1 = qh_one(a, 3); Q2 r2 = qh_two(b);\n  printf("%%.3f %%.3f %%d %%.3f %%.3f %%.3f\\n", (double)qh_add(1.25Q, 2), (double)r1.v, r2.c, (double)r2.v, qh_three(c, 1, 2, 1, 2, 3, 4, 5, 6, 4), (double)qh_var(3, 1.0Q, 2.0Q, 0.5Q));\n  return 0;\n}\n' > q96main.c
  clang -c q96h.c -o q96h.o && "$CICILI" q96main.c q96h.o -o q96a && ./q96a > q96a.out && "$CICILI" -c q96h.c -o q96k.o && clang q96main.c q96k.o -o q96b && ./q96b > q96b.out && clang q96main.c q96h.c -o q96r && ./q96r > q96r.out && cmp -s q96a.out q96r.out && cmp -s q96b.out q96r.out && echo same && cat q96r.out ;;
  *) echo same; echo "3.250 4.500 98 -2.250 28.750 3.500" ;; esac)" "same
3.250 4.500 98 -2.250 28.750 3.500"
check "GCC's #pragma weak A = B where the unit does not declare A: the alias of a function and of an object, the pragma before its target and after it, a static target and none, as clang 23's IR, a target declared alone and a use before the pragma in its words, and another unit's call of the alias (1.6.96)" "$(printf '#pragma weak w1 = f1\n#pragma weak w2 = v2\n#pragma weak w4 = s4\n#pragma weak w5 = f5\nint f1(int a, char *b) { return a + *b; }\nlong v2[3] = {1,2,3};\nstatic int s4(void) { return 4; }\nint main(void) { return s4() - 4; }\n#pragma weak w6 = f6\nint f6(void) { return 6; }\n' > wk96.c; printf '#pragma weak w3 = e3\nextern int e3(void);\nint main(void) { return 0; }\n' > wk96b.c; printf 'int r2(int x) { return x + 1; }\nint main(void) { return a2(4); }\n#pragma weak a2 = r2\n' > wk96c.c; printf '#pragma weak dbl_alias = dbl\nint dbl(int x) { return 2 * x; }\n' > wk96l.c; printf '#include <stdio.h>\nint dbl_alias(int);\nint main(void) { printf("%%d\\n", dbl_alias(21)); return 0; }\n' > wk96m.c; "$CICILI" -S -emit-llvm wk96.c -o wk96.ll 2>&1; grep ' alias ' wk96.ll | sed 's/ dso_local//'; for f in wk96b wk96c; do "$CICILI" -std=c17 -fsyntax-only $f.c 2>&1 | cq_words; done; "$CICILI" -c wk96l.c -o wk96l.o && "$CICILI" wk96m.c wk96l.o -o wk96 && ./wk96)" "$(clang -w -S -emit-llvm wk96.c -o - | grep ' alias ' | sed 's/ dso_local//'; for f in wk96b wk96c; do clang -std=c17 -fsyntax-only $f.c 2>&1 | cq_words; done; echo 42)"
check "a call of a __builtin_ name that clang does not know, in a body and in a global's initializer, and the name as a value, in clang's words, and in C++ in clang++'s (1.6.96)" "$(printf 'int main(void) { int a = __builtin_foo(1); return a; }\n' > ub96a.c; printf 'int g = __builtin_nope(2);\nint main(void) { return g; }\n' > ub96b.c; printf 'int main(void) { return __builtin_bar != 0; }\n' > ub96c.c; printf 'int main() { int a = __builtin_foo(1); return a; }\n' > ub96d.cpp; for f in ub96a.c ub96b.c ub96c.c; do "$CICILI" -fsyntax-only $f 2>&1 | grep ': error:'; done; "${CICILI}++" -fsyntax-only ub96d.cpp 2>&1 | grep ': error:')" "$(for f in ub96a.c ub96b.c ub96c.c; do clang -fsyntax-only $f 2>&1 | grep ': error:' | head -1 | sed 's/^\([^:]*\):\([0-9]*\):[0-9]*: error:/\1:\2: error:/'; done; clang++ -fsyntax-only ub96d.cpp 2>&1 | grep ': error:' | sed 's/^\([^:]*\):\([0-9]*\):[0-9]*: error:/\1:\2: error:/')"
cpu96_norm() { sed -n 's/.*load i[0-9]*, ptr .*\(@__[a-z0-9_]*\)\(, i64 \([0-9]*\)\)\{0,1\}).*/L \1 \3/p; s/.*load i[0-9]*, ptr \(@__[a-z0-9_]*\), align.*/L \1 /p; s/.* = and i[0-9]* [^,]*, \(-\{0,1\}[0-9]*\)$/A \1/p; s/.* = icmp eq i[0-9]* [^,]*, \(-\{0,1\}[0-9]*\)$/E \1/p; s/.*ret i32 \([0-9][0-9]*\)$/R \1/p' "$1" | tr '\n' ' '; }
check "clang's CPU builtins read the C runtime's tables as clang 23 reads them: every x86-64 feature and level, every CPU name, every aarch64 feature and two joined by +, and a name that is none, their loads, masks and values as clang's IR (1.6.96)" "$(grep -o "ir_cpu_feature(x86, '[^']*'" "$ROOT/library/ccl_ir.pl" | sed "s/.*'\(.*\)'/\1/" | awk '{ printf "int s%d(void) { return __builtin_cpu_supports(\"%s\"); }\n", NR, $0 } END { print "int s0(void) { return __builtin_cpu_supports(\"nosuch\"); }" }' > cpu96s.c; grep -o "ir_cpu_is('[^']*'" "$ROOT/library/ccl_ir.pl" | sed "s/.*'\(.*\)'/\1/" | awk '{ printf "int i%d(void) { return __builtin_cpu_is(\"%s\"); }\n", NR, $0 }' > cpu96i.c; grep -o "ir_cpu_feature(aarch64, '[^']*'" "$ROOT/library/ccl_ir.pl" | sed "s/.*'\(.*\)'/\1/" | awk '{ printf "int a%d(void) { return __builtin_cpu_supports(\"%s\"); }\n", NR, $0 } END { print "int a0(void) { return __builtin_cpu_supports(\"sve2+bf16\") + __builtin_cpu_supports(\"sve+nosuch\"); }" }' > cpu96a.c; wc -l < cpu96s.c | tr -d ' '; wc -l < cpu96i.c | tr -d ' '; wc -l < cpu96a.c | tr -d ' '; "$CICILI" --target=x86_64-linux-gnu -S -emit-llvm cpu96s.c -o cpu96s.ll && cpu96_norm cpu96s.ll | md5sum; "$CICILI" --target=x86_64-linux-gnu -S -emit-llvm cpu96i.c -o cpu96i.ll && cpu96_norm cpu96i.ll | md5sum; "$CICILI" --target=aarch64-linux-gnu -S -emit-llvm cpu96a.c -o cpu96a.ll && cpu96_norm cpu96a.ll | md5sum)" "$(echo 107; echo 77; echo 46; clang --target=x86_64-linux-gnu -w -O0 -S -emit-llvm cpu96s.c -o cpu96s.ref.ll && cpu96_norm cpu96s.ref.ll | md5sum; clang --target=x86_64-linux-gnu -w -O0 -S -emit-llvm cpu96i.c -o cpu96i.ref.ll && cpu96_norm cpu96i.ref.ll | md5sum; clang --target=aarch64-linux-gnu -w -O0 -S -emit-llvm cpu96a.c -o cpu96a.ref.ll && cpu96_norm cpu96a.ref.ll | md5sum)"
check "clang's CPU builtins' faults in its words: a CPU name that names none, an operand that is no string literal, and the init and a CPU name on aarch64 (1.6.96)" "$(printf 'int b(void) { return __builtin_cpu_is("nosuch"); }\n' > cpu96w1.c; printf 'int d(const char *s) { return __builtin_cpu_supports(s); }\n' > cpu96w2.c; printf 'int a(void) {\n  __builtin_cpu_init();\n  return 0;\n}\n' > cpu96w3.c; printf 'int b(void) {\n  return __builtin_cpu_is("intel");\n}\n' > cpu96w4.c; for f in cpu96w1 cpu96w2; do "$CICILI" --target=x86_64-linux-gnu -fsyntax-only $f.c 2>&1 | cq_words; done; for f in cpu96w3 cpu96w4; do "$CICILI" --target=aarch64-linux-gnu -fsyntax-only $f.c 2>&1 | cq_words; done)" "$(for f in cpu96w1 cpu96w2; do clang --target=x86_64-linux-gnu -fsyntax-only $f.c 2>&1 | cq_words; done; for f in cpu96w3 cpu96w4; do clang --target=aarch64-linux-gnu -fsyntax-only $f.c 2>&1 | cq_words; done)"

# C++: A MEMBER OF ITS OWN RECORD'S TYPE AND AN ARRAY OF NO CONSTANT BOUND AT FILE SCOPE AND AS A MEMBER, IN CLANG++'S WORDS (1.6.95;
# cpp_self_members/1, ck_decl_fault/3, ccl_mf_fault/4): the first was a stack overflow, the others built, where clang++ 23 refuses
# them; the forms beside them that clang++ takes build
check "C++: a member of its own record's type -- by value, an array of it, a nested record's of its own and of the outer one, a nested record's that no member holds, a record's defined in an object's declaration, a union's, a class's, in a namespace, by its elaborated name -- and records that hold pointers to their type, a static member of it and another record that holds it, in clang++'s words (1.6.95)" "$(for nb in 'a95_1:struct M {\n  int a;\n  M self;\n};\nint main() { return 0; }\n' 'a95_2:struct M {\n  int a;\n  M self[2];\n};\nint main() { return 0; }\n' 'a95_3:struct N { struct M { M m; } x; };\nint main() { return 0; }\n' 'a95_4:struct N {\n  struct M {\n    N n;\n  } x;\n};\nint main() { return 0; }\n' 'a95_5:union U {\n  int i;\n  U u;\n};\nint main() { return 0; }\n' 'a95_6:class C {\npublic:\n  int a;\n  C c;\n};\nint main() { return 0; }\n' 'a95_7:namespace q {\n  struct M {\n    M m;\n  };\n}\nint main() { return 0; }\n' 'a95_8:struct M {\n  struct M m;\n};\nint main() { return 0; }\n' 'a95_10:struct N {\n  struct M {\n    M m;\n  };\n  int a;\n};\nint main() { return 0; }\n' 'a95_11:struct M {\n  int a;\n  M x;\n} m;\nint main() { return 0; }\n' 'a95_9:struct M { int v; M *next; static M inst; M &self() { return *this; } };\nM M::inst = { 7, nullptr };\nstruct A;\nstruct B { A *a; int k; };\nstruct A { B b; int z; };\nint main() { A a = { { nullptr, 8 }, 9 }; return a.b.k + a.z + M::inst.v - 24; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x95.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "a95_1.cpp:3: error: field has incomplete type 'M'
a95_2.cpp:3: error: field has incomplete type 'M'
a95_3.cpp:1: error: field has incomplete type 'M'
a95_4.cpp:3: error: field has incomplete type 'N'
a95_5.cpp:3: error: field has incomplete type 'U'
a95_6.cpp:4: error: field has incomplete type 'C'
a95_7.cpp:3: error: field has incomplete type 'M'
a95_8.cpp:2: error: field has incomplete type 'struct M'
a95_10.cpp:3: error: field has incomplete type 'M'
a95_11.cpp:3: error: field has incomplete type 'M'
a95_9.cpp: builds"
check "C++: an array of no constant bound at file scope -- a global's, a static's, a pointer's to one, a typedef's, a namespace's, an extern's bound, a call's, a static member's definition and declaration -- and a member's, and the bounds beside them that C++ takes, in clang++'s words (1.6.95)" "$(for nb in 'b95_1:int n = 3;\nint a[n];\nint main() { return 0; }\n' 'b95_2:int n = 2;\nstatic int a[n];\nint main() { return 0; }\n' 'b95_3:int n = 2;\nint (*p)[n];\nint main() { return 0; }\n' 'b95_4:int n = 2;\ntypedef int T[n];\nint main() { return 0; }\n' 'b95_5:int n = 2;\nnamespace q { int a[n]; }\nint main() { return 0; }\n' 'b95_6:extern int n;\nint a[n];\nint main() { return 0; }\n' 'b95_7:int f();\nint a[f()];\nint main() { return 0; }\n' 'b95_8:struct S { static int a[]; };\nint n = 2;\nint S::a[n];\nint main() { return 0; }\n' 'b95_9:int n = 2;\nstruct S {\n  int a[n];\n};\nint main() { return 0; }\n' 'b95_11:int n = 2;\nstruct S {\n  static int a[n];\n};\nint main() { return 0; }\n' 'b95_10:const int n1 = 3;\nconstexpr int n2 = 4;\nenum { N3 = 5 };\nint a1[n1], a2[n2], a3[N3], a4[sizeof(int)];\nstruct S { static const int n = 2; int a[n]; };\ntemplate <int N> struct T { int a[N]; };\nT<6> t6;\nint main() { S s; return (int)(sizeof a1 + sizeof a2 + sizeof a3 + sizeof a4 + sizeof s.a + sizeof t6.a) - 104; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x95.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "b95_1.cpp:2: error: variable length array declaration not allowed at file scope
b95_2.cpp:2: error: variable length array declaration not allowed at file scope
b95_3.cpp:2: error: variably modified type declaration not allowed at file scope
b95_4.cpp:2: error: variable length array declaration not allowed at file scope
b95_5.cpp:2: error: variable length array declaration not allowed at file scope
b95_6.cpp:2: error: variable length array declaration not allowed at file scope
b95_7.cpp:2: error: variable length array declaration not allowed at file scope
b95_8.cpp:3: error: variable length array declaration not allowed at file scope
b95_9.cpp:3: error: fields must have a constant size: 'variable length array in structure' extension will never be supported
b95_11.cpp:3: error: variable length array declaration not allowed at file scope
b95_10.cpp: builds"
check "C++: a member of a class that a namespace declares and has not defined, named with its scope from outside -- by value, an array of it, in another namespace -- and a complete class of the scope beside an incomplete one of the file's, in clang++'s words (1.6.95)" "$(for nb in 'c95_1:namespace q { struct I; }\nstruct M { q::I i; };\nint main() { return 0; }\n' 'c95_2:namespace q { struct I; }\nstruct M {\n  int a;\n  q::I i[2];\n};\nint main() { return 0; }\n' 'c95_3:namespace q { struct I; }\nnamespace r {\n  struct M {\n    q::I i;\n  };\n}\nint main() { return 0; }\n' 'c95_4:struct I;\nnamespace q { struct I { int v; }; }\nstruct M { q::I i; };\nint main() { M m; m.i.v = 3; return m.i.v - 3; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x95.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "c95_1.cpp:2: error: field has incomplete type 'q::I'
c95_2.cpp:4: error: field has incomplete type 'q::I'
c95_3.cpp:4: error: field has incomplete type 'q::I'
c95_4.cpp: builds"
# A NAMESPACE'S ITEMS, A LITERAL FOR A PARAMETER, A VALUE AFTER A LIST'S `}', C'S `&(' AND `!(', A C ENUMERATOR THAT IS NO
# CONSTANT AND TWO LEXICAL STOPS, IN CLANG'S WORDS (1.6.94; dr_syn_scope_fault/5, dr_syn_param_fault/3, dr_syn_list_end_words/3,
# dr_syn_enum_fault/3, dr_lex_step/6): each form was `syntax error: could not read this item', `lexical error' or other words,
# where clang 23 and clang++ 23 say what the place wanted; the forms beside them that clang takes build
check "C++: a namespace's, an inline namespace's, an unnamed one's, a nested one's and a linkage block's items, each asked as a file's item is -- a function's declarator and a pointer's before a value after items that build, a fault of the walk's first -- and items that build, in clang++'s words (1.6.94)" "$(for nb in 'a94_1:namespace n { int f() 1; }\nint main() { return 0; }\n' 'a94_2:namespace n {\n  int g();\n  int f() 1;\n}\nint main() { return 0; }\n' 'a94_3:namespace n {\n  int x = 1;\n  int (*fp)() 2;\n}\nint main() { return 0; }\n' 'a94_4:extern \042C\042 {\n  int f(void) 1;\n}\nint main() { return 0; }\n' 'a94_5:namespace a::b {\n  struct S { int v; };\n  int h(S s) { return s.v; }\n  int f() 1;\n}\nint main() { return 0; }\n' 'a94_6:inline namespace v {\n  int y = 2;\n  int f() 1;\n}\nint main() { return 0; }\n' 'a94_7:namespace n {\n  int x = 1 2;\n  int f() 3;\n}\nint main() { return 0; }\n' 'a94_8:namespace n {\n  namespace m { int g(); }\n  int f() 1;\n}\nint main() { return 0; }\n' 'a94_9:namespace {\n  int f() 1;\n}\nint main() { return 0; }\n' 'a94_10:namespace n {\n  int g() { return 1; }\n  struct S { int a; };\n  int y = g();\n}\nint main() { return n::y - 1; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x94.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "a94_1.cpp:1: error: expected function body after function declarator
a94_2.cpp:3: error: expected function body after function declarator
a94_3.cpp:3: error: expected ';' after top level declarator
a94_4.cpp:2: error: expected function body after function declarator
a94_5.cpp:4: error: expected function body after function declarator
a94_6.cpp:3: error: expected function body after function declarator
a94_7.cpp:2: error: expected ';' after top level declarator
a94_8.cpp:3: error: expected function body after function declarator
a94_9.cpp:2: error: expected function body after function declarator
a94_10.cpp: builds"
check "C: a literal for a declarator's first parameter and for a later one, and a function's declarator before a value beside them, the second on a later line than a fault, in clang's words (1.6.94)" "$(for nb in 'b94_1:int f(1) 2;\nint main(void) { return 0; }\n' 'b94_2:int f(int a, 1);\nint main(void) { return 0; }\n' 'b94_3:typedef int T;\nint f(T a,\n  2);\nint main(void) { return 0; }\n' 'b94_4:int f(int a, int b) 1;\nint main(void) { return 0; }\n' 'b94_5:int f(int a 1),\n  g(void) 2;\nint main(void) { return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x94.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "b94_1.c:1: error: expected parameter declarator
b94_2.c:1: error: expected parameter declarator
b94_3.c:3: error: expected parameter declarator
b94_4.c:1: error: expected function body after function declarator
b94_5.c:1: error: expected ')'"
check "C++: a literal for a later parameter, and an object's initializer, in clang++'s words (1.6.94)" "$(for nb in 'c94_1:int f(int a, 1);\nint main() { return 0; }\n' 'c94_2:struct S { S(int); };\nS s(1) 2;\nint main() { return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x94.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "c94_1.cpp:1: error: expected parameter declarator
c94_2.cpp:2: error: expected ';' after top level declarator"
check "C: a value after a list's closing brace at file scope, in a block, in an assignment and in a list, and a list after &( and a group after !( at file scope, and the forms beside them that C takes, in clang's words (1.6.94)" "$(for nb in 'd94_1:struct P { int a, b; };\nstruct P p = (struct P){1, 2} 3;\nint main(void) { return 0; }\n' 'd94_2:struct P { int a, b; };\nint main(void) {\n  struct P p = (struct P){1, 2} 3;\n  return p.a;\n}\n' 'd94_3:int a[2] = {1, 2} 3;\nint main(void) { return 0; }\n' 'd94_4:struct P { int a, b; };\nint main(void) {\n  struct P p;\n  p = (struct P){1, 2} x;\n  return p.a;\n}\n' 'd94_5:struct P { int a, b; };\nstruct P q[2] = { {1, 2} 3 };\nint main(void) { return 0; }\n' 'd94_6:struct P { int a, b; };\nstruct P *q = &(struct P){1 2};\nint main(void) { return 0; }\n' 'd94_7:int x = !(1 2);\nint main(void) { return 0; }\n' 'd94_8:struct P { int a, b; };\nstruct P *q = &(struct P){1, 2};\nint a[2] = {1, 2}, b = !(0), c = ~(0);\nint main(void) { return q->b + a[1] + b + c - 4; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x94.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "d94_1.c:2: error: expected ';' after top level declarator
d94_2.c:3: error: expected ';' at end of declaration
d94_3.c:1: error: expected ';' after top level declarator
d94_4.c:4: error: expected ';' after expression
d94_5.c:2: error: expected '}'
d94_6.c:2: error: expected '}'
d94_7.c:1: error: expected ')'
d94_8.c: builds"
check "C: an enumerator's value that is no constant -- a cast of an object, an operation over one, a call, after sizeof's, on the value's later line, in a typedef's enumeration, after another enumeration's enumerator -- and the values beside them that C takes, in clang's words (1.6.94)" "$(for nb in 'e94_1:int g = 1;\nenum { E = (int)g };\nint main(void) { return 0; }\n' 'e94_2:int g = 1;\nenum { E = g + 1 };\nint main(void) { return 0; }\n' 'e94_3:int f(void);\nenum { E = f() };\nint main(void) { return 0; }\n' 'e94_4:int g = 1;\nenum { A = 1, B = sizeof g, C = g };\nint main(void) { return 0; }\n' 'e94_5:int g = 1;\nenum {\n  A = 1,\n  B = A +\n    g\n};\nint main(void) { return 0; }\n' 'e94_6:int g = 1;\ntypedef enum T { X, Y = X + 2, Z = g } T;\nint main(void) { return 0; }\n' 'e94_7:enum O { P = 3 };\nint g = 1;\nenum { A = P + 1, B = g };\nint main(void) { return 0; }\n' 'e94_8:const int n = 2;\nint g = 1;\nenum O { P = 3 };\nenum { A = P + n, B = sizeof g, C };\nint main(void) { return A + B + C - 14; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x94.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "e94_1.c:2: error: expression is not an integer constant expression
e94_2.c:2: error: expression is not an integer constant expression
e94_3.c:2: error: expression is not an integer constant expression
e94_4.c:2: error: expression is not an integer constant expression
e94_5.c:5: error: expression is not an integer constant expression
e94_6.c:2: error: expression is not an integer constant expression
e94_7.c:3: error: expression is not an integer constant expression
e94_8.c: builds"
check "C++: an enumerator's value that is no constant, on one line and its name on a later line than its enumeration's, in clang++'s words (1.6.94)" "$(for nb in 'f94_1:int g = 1;\nenum { E = (int)g };\nint main() { return 0; }\n' 'f94_2:int f();\nenum { E = f() };\nint main() { return 0; }\n' 'f94_3:int g = 1;\nenum E {\n  A = 1,\n  B = A +\n    g\n};\nint main() { return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x94.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "f94_1.cpp:2: error: expression is not an integral constant expression
f94_2.cpp:2: error: expression is not an integral constant expression
f94_3.cpp:4: error: expression is not an integral constant expression"
check "C: a lexical stop after a do's statement that no block holds and its while, in a parameter list inside a parameter list, and after a do's whole statement, in clang's words (1.6.94)" "$(for nb in 'g94_1:int main(void) {\n  int x = 0;\n  do x++; while (x) @\n  return 0;\n}\n' 'g94_2:int f(int (*g)(@));\nint main(void) { return 0; }\n' 'g94_3:int main(void) {\n  int x = 0;\n  do x++; while (x < 3);\n  x @\n  return 0;\n}\n' 'g94_4:int f(int g(@));\nint main(void) { return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x94.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "g94_1.c:3: error: expected ';' after do/while statement
g94_2.c:1: error: expected parameter declarator
g94_3.c:4: error: expected ';' after expression
g94_4.c:1: error: expected parameter declarator"
# TWO VALUES SIDE BY SIDE IN A PARENTHESIS, A POSTFIX STEP AND TWO NAMES BEFORE A STATEMENT'S END, A C++ LIST'S BRACES, A
# NAMESPACE'S BRACES, C++'S TYPE NAMES AT A STATEMENT'S HEAD, A DECLARATOR BEFORE A VALUE AT FILE SCOPE AND A CALL IN A C
# INITIALIZER, IN CLANG'S WORDS (1.6.93; dr_syn_pair/3, dr_syn_sure_list/3, dr_syn_ns_head/1, dr_syn_has_type/1,
# dr_syn_decl_fault/5): each form was `syntax error: could not read this item', or other words, where clang 23 and clang++ 23
# say what the place wanted; the forms beside them that clang takes build
check "C: two values side by side in a parenthesis -- a condition's, a do's while's, a call's, a group's, a for's third clause, a parameter list --, on one line and on two, and the forms beside them that C takes, two strings and a cast, in clang's words (1.6.93)" "$(for nb in 'a93_1:int main(void) {\n  int x = 0, y = 0;\n  while (x 1) x++;\n  return x + y;\n}\n' 'a93_2:int main(void) {\n  int x = 0, y = 0;\n  if (x == 1 2) x++;\n  return x + y;\n}\n' 'a93_3:int main(void) {\n  int x = 0, y = 0;\n  switch (x 1) { default: break; }\n  return x + y;\n}\n' 'a93_4:int g(int, int);\nint main(void) {\n  int x = 0, y = 0;\n  y = g(1 2, 3);\n  return x + y;\n}\n' 'a93_5:int main(void) {\n  int x = 0, y = 0;\n  y = (1 2);\n  return x + y;\n}\n' 'a93_6:int main(void) {\n  int x = 0, y = 0;\n  while (x\n    1) x++;\n  return x + y;\n}\n' 'a93_7:int g(int);\nint main(void) {\n  int x = 0, y = 0;\n  y = g(1\n    2);\n  return x + y;\n}\n' 'a93_8:int main(void) {\n  int x = 0, y = 0;\n  while (x y) x++;\n  return x + y;\n}\n' 'a93_9:int main(void) {\n  int x = 0, y = 0;\n  for (;; x 1) break;\n  return x + y;\n}\n' 'a93_10:int f(int a 1);\nint main(void) { return 0; }\n' 'a93_11:int main(void) {\n  int x = 0, y = 0;\n  while (x++ y) ;\n  return x + y;\n}\n' 'a93_12:int main(void) {\n  int x = 0, y = 0;\n  do x++; while (x 1);\n  return x + y;\n}\n' 'a93_13:int main(void) {\n  int x = 0, y = 0;\n  for (x = 0; x < 3 4; x++) ;\n  return x + y;\n}\n' 'a93_14:int main(void) {\n  int x = 0, y = 0;\n  for (x = 0 1; x < 3; x++) ;\n  return x + y;\n}\n' 'a93_15:int h(const char *s) { return s[0]; }\nint main(void) {\n  int x = 0;\n  while ((int) x) x++;\n  return h(\042a\042 \042b\042) - 97 + x;\n}\n' 'a93_16:int main(void) {\n  int x = 0, y = 0;\n  return (x\n    1);\n  return x + y;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x93.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "a93_1.c:3: error: expected ')'
a93_2.c:3: error: expected ')'
a93_3.c:3: error: expected ')'
a93_4.c:4: error: expected ')'
a93_5.c:3: error: expected ')'
a93_6.c:4: error: expected ')'
a93_7.c:5: error: expected ')'
a93_8.c:3: error: expected ')'
a93_9.c:3: error: expected ')'
a93_10.c:1: error: expected ')'
a93_11.c:3: error: expected ')'
a93_12.c:3: error: expected ')'
a93_13.c:3: error: expected ';' in 'for' statement specifier
a93_14.c:3: error: expected ';' in 'for' statement specifier
a93_15.c: builds
a93_16.c:4: error: expected ')'"
check "C++: two values side by side in a parenthesis, a literal before its user-defined suffix and a condition's declaration beside them, in clang++'s words (1.6.93)" "$(for nb in 'b93_1:int main() {\n  int x = 0, y = 0;\n  if (x 1) x++;\n  return x + y;\n}\n' 'b93_2:int g(int, int);\nint main() {\n  int x = 0, y = 0;\n  y = g(1, 2 3);\n  return x + y;\n}\n' 'b93_3:int main() {\n  int x = 0, y = 0;\n  auto f = [](int a) -> int { return a; };\n  y = f(1 2);\n  return x + y;\n}\n' 'b93_4:int main() {\n  int x = 0, y = 0;\n  while (x++ 1) ;\n  return x + y;\n}\n' 'b93_5:int main() {\n  int x = 0, y = 0;\n  switch (y\n    1) { default: break; }\n  return x + y;\n}\n' 'b93_6:int main() {\n  int x = 0, y = 0;\n  y = (x 2);\n  return x + y;\n}\n' 'b93_7:constexpr long double operator\042\042_km(long double v) { return v; }\nint f(long double v) { return (int)v; }\nint main() { return f(1.0_km) - 1; }\n' 'b93_8:int main() {\n  int x = 0, y = 0;\n  if (int z = x) y = z;\n  return x + y;\n}\n' 'b93_9:int g(int, int);\nint main() {\n  int x = 0, y = 0;\n  y = g(1 x, 2) + (3\n    4);\n  return x;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x93.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "b93_1.cpp:3: error: expected ')'
b93_2.cpp:4: error: expected ')'
b93_3.cpp:4: error: expected ')'
b93_4.cpp:3: error: expected ')'
b93_5.cpp:4: error: expected ')'
b93_6.cpp:3: error: expected ')'
b93_7.cpp: builds
b93_8.cpp: builds
b93_9.cpp:4: error: expected ')'"
check "C: a postfix step and two names before a statement's end on one line, and a typedef of a typedef's name before a stop, in clang's words (1.6.93)" "$(for nb in 'c93_1:int main(void) {\n  int x = 0, y = 0;\n  x++ x;\n  return x + y;\n}\n' 'c93_2:int main(void) {\n  int x = 0, y = 0;\n  x = y y;\n  return x + y;\n}\n' 'c93_3:int main(void) {\n  int x = 0, y = 0;\n  x-- 1;\n  return x + y;\n}\n' 'c93_4:int main(void) {\n  int x = 0, y = 0;\n  y += x x;\n  return x + y;\n}\n' 'c93_5:typedef int T;\nint main(void) {\n  typedef T U;\n  U u = 1 2;\n  return u;\n}\n' 'c93_6:int main(void) {\n  int x = 0, y = 0;\n  x = y\n    y;\n  return x + y;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x93.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "c93_1.c:3: error: expected ';' after expression
c93_2.c:3: error: expected ';' after expression
c93_3.c:3: error: expected ';' after expression
c93_4.c:3: error: expected ';' after expression
c93_5.c:4: error: expected ';' at end of declaration
c93_6.c:3: error: expected ';' after expression"
check "C++: a postfix step, two names, and a literal and a name that is no suffix's, before a statement's end on one line, in clang++'s words (1.6.93)" "$(for nb in 'd93_1:int main() {\n  int x = 0, y = 0;\n  x++ x;\n  return x + y;\n}\n' 'd93_2:int main() {\n  int x = 0, y = 0;\n  x = y y;\n  return x + y;\n}\n' 'd93_3:int main() {\n  int x = 0, y = 0;\n  y -= x 2;\n  return x + y;\n}\n' 'd93_4:int main() {\n  int x = 0, z = 0;\n  x = 1 z;\n  z = (2\n    3);\n  return x;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x93.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "d93_1.cpp:3: error: expected ';' after expression
d93_2.cpp:3: error: expected ';' after expression
d93_3.cpp:3: error: expected ';' after expression
d93_4.cpp:3: error: expected ';' after expression"
check "C++: two values side by side in a list whose braces are surely a list's -- after =, a call's (, return, an array's ], a declaration's name -- and a lambda's body after its result's type, in clang++'s words (1.6.93)" "$(for nb in 'e93_1:int main() {\n  int a[2] = {1\n    2};\n  return 0;\n}\n' 'e93_2:struct S { int a, b; };\nint main() {\n  S s{1 2};\n  return 0;\n}\n' 'e93_3:struct S { int a, b; };\nvoid f(S);\nint main() {\n  f({1 2});\n  return 0;\n}\n' 'e93_4:struct S { int a, b; };\nS f() {\n  return {1 2};\n}\nint main() { return 0; }\n' 'e93_5:int main() {\n  int a[2]{1 2};\n  return 0;\n}\n' 'e93_6:int main() {\n  int x{1 2};\n  return 0;\n}\n' 'e93_7:int main() {\n  auto f = [](int a) -> int { int x = 1 2; return x; };\n  return 0;\n}\n' 'e93_8:int main() {\n  auto f = [](int a) -> int { int x = a; return x; };\n  int b[2] = {1, 2};\n  return f(b[0]) - 1;\n}\n' 'e93_9:struct S { int a, b; };\nint main() {\n  S s = {1, 2};\n  S t{3, 4};\n  return s.a + t.b - 5;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x93.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "e93_1.cpp:3: error: expected '}'
e93_2.cpp:3: error: expected '}'
e93_3.cpp:4: error: expected '}'
e93_4.cpp:3: error: expected '}'
e93_5.cpp:2: error: expected '}'
e93_6.cpp:2: error: expected '}'
e93_7.cpp:2: error: expected ';' at end of declaration
e93_8.cpp: builds
e93_9.cpp: builds"
check "C++: a namespace's and a linkage block's braces as file scope, a typedef's, a class's and an alias's name and two names after it, and a member function's qualifier before a value, in clang++'s words (1.6.93)" "$(for nb in 'f93_1:namespace n { int x = 1 2; }\nint main() { return 0; }\n' 'f93_2:typedef int T;\nnamespace n { T a b; }\nint main() { return 0; }\n' 'f93_3:extern \042C\042 { int x = 1 2; }\nint main() { return 0; }\n' 'f93_4:typedef int T;\nT a b;\nint main() { return 0; }\n' 'f93_5:typedef int T;\nint main() {\n  T a b;\n  return 0;\n}\n' 'f93_6:struct S { int a; };\nint main() {\n  S s t;\n  return 0;\n}\n' 'f93_7:class C { public: int a; };\nint main() {\n  C c d;\n  return 0;\n}\n' 'f93_8:using U = int;\nint main() {\n  U a b;\n  return 0;\n}\n' 'f93_9:struct S { int a b; };\nint main() { return 0; }\n' 'f93_10:struct S { int f() const 1; };\nint main() { return 0; }\n' 'f93_11:namespace n {\n  int x = 1;\n}\nnamespace m { int y = 1 2; }\nint main() { return 0; }\n' 'f93_12:template <class T> int f(T v) { T x = v; return (int)x; }\nusing U = int;\nint main() { U u = 0; return f(u); }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x93.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "f93_1.cpp:1: error: expected ';' after top level declarator
f93_2.cpp:2: error: expected ';' after top level declarator
f93_3.cpp:1: error: expected ';' after top level declarator
f93_4.cpp:2: error: expected ';' after top level declarator
f93_5.cpp:3: error: expected ';' at end of declaration
f93_6.cpp:3: error: expected ';' at end of declaration
f93_7.cpp:3: error: expected ';' at end of declaration
f93_8.cpp:3: error: expected ';' at end of declaration
f93_9.cpp:1: error: expected ';' at end of declaration list
f93_10.cpp:1: error: expected ';' at end of declaration list
f93_11.cpp:4: error: expected ';' after top level declarator
f93_12.cpp: builds"
check "C: a declarator before a value at file scope -- a function's that a group holds, one after a comma, a pointer's to a function, an array's, a pointer's, a struct's --, a qualifier after a function's declarator, and a call in an initializer, a builtin's among them, in clang's words (1.6.93)" "$(for nb in 'g93_1:int (*f(void))(int) 1;\nint main(void) { return 0; }\n' 'g93_2:int x = 1, f(void) 2;\nint main(void) { return 0; }\n' 'g93_3:int f(void) const;\nint main(void) { return 0; }\n' 'g93_4:int (*fp)(void) 1;\nint main(void) { return 0; }\n' 'g93_5:int a, f(int) 2;\nint main(void) { return 0; }\n' 'g93_6:int *f(void) volatile;\nint main(void) { return 0; }\n' 'g93_7:typedef int T;\nT f(void) const;\nint main(void) { return 0; }\n' 'g93_8:int x[2] 1;\nint main(void) { return 0; }\n' 'g93_9:int *p 1;\nint main(void) { return 0; }\n' 'g93_10:struct S { int a; };\nstruct S s 1;\nint main(void) { return 0; }\n' 'g93_11:int g(void);\nint x = g() 1;\nint main(void) { return 0; }\n' 'g93_12:int x = __builtin_ctz(8u) 1;\nint main(void) { return 0; }\n' 'g93_13:int g(void);\nint x = g(), y 2;\nint main(void) { return 0; }\n' 'g93_14:int (*f(void))(int)\n  x;\nint main(void) { return 0; }\n' 'g93_16:int f(int a 1),\n  g(void) 2;\nint main(void) { return 0; }\n' 'g93_17:int x = (1, 2), f(void) 3;\nint main(void) { return 0; }\n' 'g93_15:int f(void) __attribute__((unused));\nint (*fp)(void) = 0;\nint a[2] = {1, 2}, *q = a;\nint main(void) { return fp == 0 && q[1] == 2 ? 0 : 1; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x93.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "g93_1.c:1: error: expected function body after function declarator
g93_2.c:1: error: expected ';' after top level declarator
g93_3.c:1: error: expected ';' after top level declarator
g93_4.c:1: error: expected ';' after top level declarator
g93_5.c:1: error: expected ';' after top level declarator
g93_6.c:1: error: expected ';' after top level declarator
g93_7.c:2: error: expected ';' after top level declarator
g93_8.c:1: error: expected ';' after top level declarator
g93_9.c:1: error: expected ';' after top level declarator
g93_10.c:2: error: expected ';' after top level declarator
g93_11.c:2: error: initializer element is not a compile-time constant
g93_12.c:1: error: expected ';' after top level declarator
g93_13.c:2: error: initializer element is not a compile-time constant
g93_14.c:2: error: expected function body after function declarator
g93_16.c:1: error: expected ')'
g93_17.c:1: error: expected ';' after top level declarator
g93_15.c: builds"
check "C++: a declarator before a value at file scope, an object's direct initializer and a call in an initializer among them, in clang++'s words (1.6.93)" "$(for nb in 'h93_1:struct S { int a; };\nS s 1;\nint main() { return 0; }\n' 'h93_2:int g();\nint x = g() 1;\nint main() { return 0; }\n' 'h93_3:struct S { S(int); };\nS s(1) 2;\nint main() { return 0; }\n' 'h93_4:int (*f())(int) 1;\nint main() { return 0; }\n' 'h93_5:int x[2] 1;\nint main() { return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x93.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "h93_1.cpp:2: error: expected ';' after top level declarator
h93_2.cpp:2: error: expected ';' after top level declarator
h93_3.cpp:2: error: expected ';' after top level declarator
h93_4.cpp:1: error: expected function body after function declarator
h93_5.cpp:1: error: expected ';' after top level declarator"
check "C: the forms beside them -- a for's third clause on a later line, a postfix step before a for's block, a literal and a name in a call, two strings and a group, a for's body before a stop, a declarator on two lines, a K&R list, an asm label, a typedef's cast before a stop, two strings in a list -- in clang's words (1.6.93)" "$(for nb in 'i93_1:int main(void) {\n  int x = 0, y = 0;\n  for (;\n    ;\n    x 1) break;\n  return x + y;\n}\n' 'i93_2:int main(void) {\n  int x = 0, y = 0;\n  for (x = 0; x < 3; x++ {\n    y++;\n  }\n  return x + y;\n}\n' 'i93_3:int g(int);\nint main(void) {\n  int x = 0, y = 0;\n  y = g(2 x);\n  return x + y;\n}\n' 'i93_4:int h(const char *s);\nint main(void) {\n  int x = 0, y = 0;\n  y = h(\042a\042\n    \042b\042) + (1\n    2);\n  return x + y;\n}\n' 'i93_5:int main(void) {\n  int x = 0, y = 0;\n  for (;;) x = y y;\n  return x + y;\n}\n' 'i93_6:int (*fp)(void)\n  1;\nint main(void) { return 0; }\n' 'i93_7:int x = 1\n  2, f(void)\n  3;\nint main(void) { return 0; }\n' 'i93_8:int f(a) 1;\nint main(void) { return 0; }\n' 'i93_9:int x __asm__(\042y\042) 1;\nint main(void) { return 0; }\n' 'i93_10:typedef int T;\nint main(void) {\n  T x = 0;\n  int y = (T) x;\n  y = (x\n    1);\n  return y;\n}\n' 'i93_11:int main(void) {\n  int x = 0, y = 0;\n  for (x = 0; x < 3; x++) y++;\n  y = (x\n    1);\n  return y;\n}\n' 'i93_12:const char *a[] = {\042a\042\n  \042b\042, \042c\042 1};\nint main(void) { return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x93.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "i93_1.c:5: error: expected ')'
i93_2.c:3: error: expected ')'
i93_3.c:4: error: expected ')'
i93_4.c:6: error: expected ')'
i93_5.c:3: error: expected ';' after expression
i93_6.c:1: error: expected ';' after top level declarator
i93_7.c:1: error: expected ';' after top level declarator
i93_8.c:1: error: expected function body after function declarator
i93_9.c:1: error: expected ';' after top level declarator
i93_10.c:6: error: expected ')'
i93_11.c:5: error: expected ')'
i93_12.c:2: error: expected '}'"
check "C++: the forms beside them -- a user-defined literal in a list, in a declaration and in a call before a stop, a list after a call's comma, a GNU statement expression, an inline namespace, a final class's members, a namespace left open, a template's parameter's name as an object's, an unsure list's lists and a statement after one, a standard suffix's literal, a suffix's name on a later line -- in clang++'s words (1.6.93)" "$(for nb in 'j93_1:constexpr long double operator\042\042_km(long double v) { return v; }\nint main() {\n  long double a[2] = {1.0_km\n    , 2 3};\n  return 0;\n}\n' 'j93_2:struct S { int a, b; };\nvoid f(int, S);\nint main() {\n  f(1, {1 2});\n  return 0;\n}\n' 'j93_3:int main() {\n  int y = ({ int z = 1 2; z; });\n  return y;\n}\n' 'j93_4:inline namespace v { int x = 1 2; }\nint main() { return 0; }\n' 'j93_5:class C final {\n  int a b;\n};\nint main() { return 0; }\n' 'j93_6:constexpr long double operator\042\042_km(long double v) { return v; }\nint main() {\n  long double x = 1.0_km;\n  int y = 1 2;\n  return 0;\n}\n' 'j93_7:namespace n {\n  int x = 1;\n' 'j93_8:constexpr long double operator\042\042_km(long double v) { return v; }\nint f(long double, int);\nint main() {\n  int y = f(1.0_km, 2 3);\n  return y;\n}\n' 'j93_9:template <class T> int f(T v) { return v; }\nint main() {\n  int T = 0;\n  T = 1 2;\n  return T;\n}\n' 'j93_10:struct P { int a, b; };\ntemplate <class T> struct V { T a, b; };\nint main() {\n  int y = 0;\n  auto v = V<P>{ {1, 2}, {y 2} };\n  return y;\n}\n' 'j93_11:unsigned long long operator\042\042s(unsigned long long v) { return v; }\nint main() {\n  unsigned long long a[2] = {1s, 2 3};\n  return 0;\n}\n' 'j93_12:int _y = 0;\nint g(int, int);\nint main() {\n  int y = g(1\n    _y, 2) + (3\n    4);\n  return y;\n}\n' 'j93_13:struct P { int a, b; };\ntemplate <class T> struct V { T a, b; };\nint main() {\n  auto v = V<P>{ {1, 2}, {3, 4} };\n  int y = 1 2;\n  return y;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x93.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "j93_1.cpp:4: error: expected '}'
j93_2.cpp:4: error: expected '}'
j93_3.cpp:2: error: expected ';' at end of declaration
j93_4.cpp:1: error: expected ';' after top level declarator
j93_5.cpp:2: error: expected ';' at end of declaration list
j93_6.cpp:4: error: expected ';' at end of declaration
j93_7.cpp:2: error: expected '}'
j93_8.cpp:4: error: expected ')'
j93_9.cpp:4: error: expected ';' after expression
j93_10.cpp:5: error: expected '}'
j93_11.cpp:3: error: expected '}'
j93_12.cpp:5: error: expected ')'
j93_13.cpp:5: error: expected ';' at end of declaration"
# A REFERENCE MEMBER'S LIST OR CAST, A RECORD DEFINED IN A DECLARATION, A BIT COUNT IN A BOUND, A FUNCTION'S DECLARATOR BEFORE A
# VALUE, A TYPEDEF'S NAME AT A STATEMENT'S HEAD, A COMPOUND LITERAL'S LIST AT FILE SCOPE AND AN ENUMERATOR OVER A CONST FLOATING
# OBJECT, IN CLANG'S WORDS (1.6.92; cpp_ref_member_lists/3, cpp_decl_record_members/2, ck_runtime_term/2, dr_syn_fn_body/3,
# dr_syn_types_note/1, dr_syn_brace_kind/4, ccl_float_shaped/1): each was `not lowered yet', built, refused, or `syntax error:
# could not read this item'
check "C++: a reference member's mem-initializer of a list or a cast -- a parenthesized braced list, a braced list inside the braces, for a const, a non-const and an rvalue reference, a functional cast of a scalar, a literal true -- in clang++'s words (1.6.92)" "$(for nb in 'a92_1:struct R { const int &c; R() : c{{7}} {} };\nint main() { R r; return 0; }\n' 'a92_2:struct R { const int &c; R() : c({7}) {} };\nint main() { R r; return 0; }\n' 'a92_3:struct R { const int &c; R() : c{int{7}} {} };\nint main() { R r; return 0; }\n' 'a92_4:struct R { const int &c; R() : c(int{7}) {} };\nint main() { R r; return 0; }\n' 'a92_5:struct R { const double &c; R() : c{{1.5}} {} };\nint main() { R r; return 0; }\n' 'a92_6:struct R { int &c; int v; R() : c({v}) {} };\nint main() { R r; return 0; }\n' 'a92_7:struct R { const double &c; R() : c((1.5)) {} };\nint main() { R r; return 0; }\n' 'a92_8:struct R { const int &c; R() : c{true} {} };\nint main() { R r; return 0; }\n' 'a92_9:struct R { const long &c; R() : c(long(7)) {} };\nint main() { R r; return 0; }\n' 'a92_10:struct R { const int &c; int v = 1; R() : c{{v}} {} };\nint main() { R r; return 0; }\n' 'a92_11:struct R { int &c; R() : c{{7}} {} };\nint main() { R r; return 0; }\n' 'a92_12:struct R { int &&c; R() : c{{7}} {} };\nint main() { R r; return 0; }\n' 'a92_13:struct R { const int &c; int v; R() : c({v, 2}) {} };\nint main() { R r; return 0; }\n' 'a92_14:struct R { const int &c; R() : c(double(7)) {} };\nint main() { R r; return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x92.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "a92_1.cpp:1: error: reference member 'c' binds to a temporary object whose lifetime would be shorter than the lifetime of the constructed object
a92_2.cpp:1: error: cannot initialize reference type 'const int &' with a parenthesized initializer list
a92_3.cpp:1: error: reference member 'c' binds to a temporary object whose lifetime would be shorter than the lifetime of the constructed object
a92_4.cpp:1: error: reference member 'c' binds to a temporary object whose lifetime would be shorter than the lifetime of the constructed object
a92_5.cpp:1: error: reference member 'c' binds to a temporary object whose lifetime would be shorter than the lifetime of the constructed object
a92_6.cpp:1: error: cannot initialize reference type 'int &' with a parenthesized initializer list
a92_7.cpp:1: error: reference member 'c' binds to a temporary object whose lifetime would be shorter than the lifetime of the constructed object
a92_8.cpp:1: error: reference member 'c' binds to a temporary object whose lifetime would be shorter than the lifetime of the constructed object
a92_9.cpp:1: error: reference member 'c' binds to a temporary object whose lifetime would be shorter than the lifetime of the constructed object
a92_10.cpp:1: error: reference member 'c' binds to a temporary object whose lifetime would be shorter than the lifetime of the constructed object
a92_11.cpp:1: error: non-const lvalue reference to type 'int' cannot bind to an initializer list temporary
a92_12.cpp:1: error: reference member 'c' binds to a temporary object whose lifetime would be shorter than the lifetime of the constructed object
a92_13.cpp:1: error: cannot initialize reference type 'const int &' with a parenthesized initializer list
a92_14.cpp:1: error: reference member 'c' binds to a temporary object whose lifetime would be shorter than the lifetime of the constructed object"
check "C++: a record defined in an object's or a typedef's declaration asked for its members -- an incomplete class, an abstract one, an unknown type, a union, a class with a member function, an unnamed one --, and an unknown type's member at its own line, in clang++'s words (1.6.92)" "$(for nb in 'b92_1:struct I;\nstruct M {\n  int a;\n  I i;\n} m;\nint main() { return 0; }\n' 'b92_2:struct I;\ntypedef struct M {\n  int a;\n  I i;\n} MT;\nint main() { return 0; }\n' 'b92_3:struct A { virtual void f() = 0; };\nstruct M {\n  int a;\n  A x;\n} m;\nint main() { return 0; }\n' 'b92_4:struct M {\n  int a;\n  Q q;\n} m;\nint main() { return 0; }\n' 'b92_5:struct I;\nunion U {\n  int a;\n  I i;\n} u;\nint main() { return 0; }\n' 'b92_6:struct I;\nstruct M {\n  int a;\n  I i;\n  void f() {}\n} m;\nint main() { return 0; }\n' 'b92_7:struct I;\nstatic struct M {\n  int a;\n  I i;\n} m;\nint main() { return 0; }\n' 'b92_8:struct I;\nstruct {\n  int a;\n  I i;\n} m;\nint main() { return 0; }\n' 'b92_9:struct I;\ntypedef struct {\n  int a;\n  I i;\n} T;\nint main() { return 0; }\n' 'b92_10:struct I { int v; };\nstruct M {\n  int a;\n  I i;\n} m;\nint main() { return m.a + m.i.v; }\n' 'b92_11:struct I;\nstruct M {\n  int a;\n  I *p;\n} m, *pm;\ntypedef struct N { I *q; } NT;\nint main() { return 0; }\n' 'b92_12:struct M {\n  int a;\n  Q q;\n};\nint main() { return 0; }\n' 'b92_13:struct M {\n  int a;\n  Q q;\n  void f() {}\n};\nint main() { return 0; }\n' 'b92_14:struct M {\n  int a;\n  Q f();\n};\nint main() { return 0; }\n' 'b92_15:struct M {\n  int a;\n  M(Q q);\n};\nint main() { return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x92.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "b92_1.cpp:4: error: field has incomplete type 'I'
b92_2.cpp:4: error: field has incomplete type 'I'
b92_3.cpp:4: error: field type 'A' is an abstract class
b92_4.cpp:3: error: unknown type name 'Q'
b92_5.cpp:4: error: field has incomplete type 'I'
b92_6.cpp:4: error: field has incomplete type 'I'
b92_7.cpp:4: error: field has incomplete type 'I'
b92_8.cpp:4: error: field has incomplete type 'I'
b92_9.cpp:4: error: field has incomplete type 'I'
b92_10.cpp: builds
b92_11.cpp: builds
b92_12.cpp:3: error: unknown type name 'Q'
b92_13.cpp:3: error: unknown type name 'Q'
b92_14.cpp:3: error: unknown type name 'Q'
b92_15.cpp:3: error: unknown type name 'Q'"
check "C: a bit count that folds in an array's bound, a static's and a file's, beside a const local, and one that folds not, a count of zero or of a run-time value, in clang's words (1.6.92)" "$(for nb in 'c92_1:int main(void) {\n  const int n = 2;\n  static int a[n * __builtin_ctz(8u)];\n  return (int)sizeof a / 4 - 6;\n}\n' 'c92_2:int main(void) {\n  const int n = 2;\n  static int a[n + __builtin_popcount(7u)];\n  return (int)sizeof a / 4 - 5;\n}\n' 'c92_3:int g(void);\nint main(void) {\n  static int a[__builtin_ctz((unsigned)g())];\n  return 0;\n}\n' 'c92_4:int main(void) {\n  int m = 3;\n  static int a[__builtin_popcount(m)];\n  return 0;\n}\n' 'c92_5:int a[__builtin_ffs(8) * 2];\nint main(void) { return (int)sizeof a / 4 - 8; }\n' 'c92_6:int main(void) {\n  const int n = 4;\n  static int a[__builtin_clz(1u) - 30 + n];\n  return (int)sizeof a / 4 - 5;\n}\n' 'c92_7:int z[__builtin_clz(0u) + 1];\nint main(void) { return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x92.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "c92_1.c: builds
c92_2.c: builds
c92_3.c:3: error: variable length array declaration cannot have 'static' storage duration
c92_4.c:3: error: variable length array declaration cannot have 'static' storage duration
c92_5.c: builds
c92_6.c: builds
c92_7.c:1: error: variable length array declaration not allowed at file scope"
check "C: a typedef's name and two names after it at file scope and in a block, and a function's declarator before a value, attributes between them, in clang's words (1.6.92)" "$(for nb in 'd92_1:struct S { int a; };\ntypedef int T;\nint main(void) {\n  T a b;\n  return 0;\n}\n' 'd92_2:typedef int T;\nT a b;\nint main(void) { return 0; }\n' 'd92_3:typedef int T;\nint main(void) {\n  T a b;\n  return 0;\n}\n' 'd92_4:typedef int T;\nint main(void) {\n  T a = 1 b;\n  return 0;\n}\n' 'd92_5:typedef int T;\nint main(void) {\n  int y = 0;\n  T a b;\n  return y;\n}\n' 'd92_6:int f(void) 1;\nint main(void) { return 0; }\n' 'd92_7:int f(int a) 2;\nint main(void) { return 0; }\n' 'd92_8:static int *f(void) x;\nint main(void) { return 0; }\n' 'd92_9:int f(void)\n  1;\nint main(void) { return 0; }\n' 'd92_10:typedef int T;\nT f(void) x;\nint main(void) { return 0; }\n' 'd92_11:int f(void) __attribute__((unused)) 1;\nint main(void) { return 0; }\n' 'd92_12:int g(void);\nint f(void) 1;\nint main(void) { return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x92.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "d92_1.c:4: error: expected ';' at end of declaration
d92_2.c:2: error: expected ';' after top level declarator
d92_3.c:3: error: expected ';' at end of declaration
d92_4.c:3: error: expected ';' at end of declaration
d92_5.c:4: error: expected ';' at end of declaration
d92_6.c:1: error: expected function body after function declarator
d92_7.c:1: error: expected function body after function declarator
d92_8.c:1: error: expected function body after function declarator
d92_9.c:2: error: expected function body after function declarator
d92_10.c:2: error: expected function body after function declarator
d92_11.c:1: error: expected function body after function declarator
d92_12.c:2: error: expected function body after function declarator"
check "C++: a function's declarator before a value, in clang++'s words (1.6.92)" "$(for nb in 'e92_1:int f(void) 1;\nint main(void) { return 0; }\n' 'e92_2:int f(void)\n  1;\nint main(void) { return 0; }\n' 'e92_3:typedef int T;\nT f(void) x;\nint main(void) { return 0; }\n' 'e92_4:int f(void) __attribute__((unused)) 1;\nint main(void) { return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x92.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "e92_1.cpp:1: error: expected function body after function declarator
e92_2.cpp:2: error: expected function body after function declarator
e92_3.cpp:2: error: expected function body after function declarator
e92_4.cpp:1: error: expected function body after function declarator"
check "C: a compound literal's list at file scope and in a block, and an enumerator's value over a const floating object, a cast of one and a group before a name, in clang's words (1.6.92)" "$(for nb in 'f92_1:struct P { int a, b; };\nstruct P p = (struct P){1 2};\nint main(void) { return 0; }\n' 'f92_2:int a[] = (int[]){1 2};\nint main(void) { return 0; }\n' 'f92_3:struct P { int a, b; };\nint main(void) {\n  struct P p = (struct P){1 2};\n  return p.a;\n}\n' 'f92_4:struct P { int a, b; };\nint main(void) {\n  struct P p;\n  p = (struct P){1, 2};\n  int x = 1 2;\n  return p.a + x;\n}\n' 'f92_e1:const double kd = 2.0; enum { E = (int)kd };\nint main(void) { return 0; }\n' 'f92_e2:const double kd = 2.0; int a[(int)kd];\nint main(void) { return 0; }\n' 'f92_e3:enum { E = (int)2.5 };\nint main(void) { return E - 2; }\n' 'f92_e4:enum { A = (1) B };\nint main(void) { return 0; }\n' 'f92_e5:enum { A = 1 B };\nint main(void) { return 0; }\n' 'f92_e6:const double kd = 2.5;\nenum { E = (int)(kd * 2), F = (int)-kd };\nint main(void) { return E * 10 + F + 3; }\n' 'f92_e7:const float kf = 1.75f;\nenum { E = (int)(kf + kf) };\nint main(void) { return E - 3; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x92.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "f92_1.c:2: error: expected '}'
f92_2.c:1: error: expected '}'
f92_3.c:3: error: expected '}'
f92_4.c:5: error: expected ';' at end of declaration
f92_e1.c: builds
f92_e2.c: builds
f92_e3.c: builds
f92_e4.c:1: error: missing ',' between enumerators
f92_e5.c:1: error: missing ',' between enumerators
f92_e6.c: builds
f92_e7.c: builds"
# A LEXICAL STOP AND A STOPPED READ IN CLANG'S WORDS -- A CHARACTER THAT BEGINS NO TOKEN, A LITERAL LEFT OPEN, TWO VALUES OR TWO NAMES SIDE BY
# SIDE, A GROUP'S ) BEFORE A VALUE, A LITERAL BEFORE = IN A SUBSCRIPT, asm UNDER -std=c17 -- A COROUTINE'S PROMISE ASKED IN
# CLANG++'S ORDER AND AN ALIGNMENT BUILTIN'S CLASS OPERAND AS WRITTEN (1.6.91; dr_lex_stop_words/3, dr_syn_next_statement/3,
# dr_syn_paren_kind/2, cpp_coro_members_check/2, ir_operand_aka/4): each was `lexical error', `syntax error: could not read this
# item', the promise's members named in the skeleton's order, or the class's bare name. The lexical stop's places: a declaration's
# after a typedef's name, an attribute, a tag, `*', `,', a cast and a record's closed body; a parameter list's; a block's
# statements after a condition, `do', `case', `default', `break', `continue' and `goto'; C23's; and C++'s, in clang++'s words
check "C: a character that begins no token and a literal left open, at file scope and in a block, in parentheses, a subscript, a braced list, a record and an enumeration, in clang's words of the place (1.6.91)" "$(for nb in 'a91_1:int @x;\nint main(void) { return 0; }\n' 'a91_2:int x = @1;\nint main(void) { return 0; }\n' 'a91_3:int x = 1 @ 2;\nint main(void) { return 0; }\n' 'a91_4:int f(@);\nint main(void) { return 0; }\n' 'a91_5:int f(int @);\nint main(void) { return 0; }\n' 'a91_6:int x[2 @];\nint main(void) { return 0; }\n' 'a91_7:int x[3] = { 1 @ };\nint main(void) { return 0; }\n' 'a91_8:struct S { int a @; };\nint main(void) { return 0; }\n' 'a91_9:struct S { int @a; };\nint main(void) { return 0; }\n' 'a91_10:enum E { A @ };\nint main(void) { return 0; }\n' 'a91_11:char *s = "abc;\nint main(void) { return 0; }\n' 'a91_12:int x = `1;\nint main(void) { return 0; }\n' 'a91_13:int g(int);\nint main(void) {\n  int y = 0;\n  int x = 1 @ 2;\n  return y;\n}\n' 'a91_14:int g(int);\nint main(void) {\n  int y = 0;\n  y = 1 @ 2;\n  return y;\n}\n' 'a91_15:int g(int);\nint main(void) {\n  int y = 0;\n  return 1 @;\n  return y;\n}\n' 'a91_16:int g(int);\nint main(void) {\n  int y = 0;\n  g(1 @);\n  return y;\n}\n' 'a91_17:int g(int);\nint main(void) {\n  int y = 0;\n  @;\n  return y;\n}\n' 'a91_18:#define N 3\n@\nint main(void) { return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x91.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "a91_1.c:1: error: expected identifier or '('
a91_2.c:1: error: expected expression
a91_3.c:1: error: expected ';' after top level declarator
a91_4.c:1: error: expected parameter declarator
a91_5.c:1: error: expected ')'
a91_6.c:1: error: expected ']'
a91_7.c:1: error: expected '}'
a91_8.c:1: error: expected ';' at end of declaration list
a91_9.c:1: error: expected member name or ';' after declaration specifiers
a91_10.c:1: error: expected '= constant-expression' or end of enumerator definition
a91_11.c:1: error: expected expression
a91_12.c:1: error: expected expression
a91_13.c:4: error: expected ';' at end of declaration
a91_14.c:4: error: expected ';' after expression
a91_15.c:4: error: expected ';' after return statement
a91_16.c:4: error: expected ')'
a91_17.c:4: error: expected expression
a91_18.c:2: error: expected identifier or '('"
check "C: two values side by side, a group's ) before a value, a literal before = in a subscript and two names side by side in a declaration, in clang's words, and the forms beside them that clang takes (1.6.91)" "$(for nb in 'b91_1:int x = 1 2;\nint main(void) { return 0; }\n' 'b91_2:int x = sizeof(int) 1;\nint main(void) { return 0; }\n' 'b91_3:int x = (1) 2;\nint main(void) { return 0; }\n' 'b91_4:char *s = "a" 1;\nint main(void) { return 0; }\n' 'b91_5:char *s = "a" "b";\nint main(void) { return 0; }\n' 'b91_6:int g(int);\nint main(void) {\n  int y = 0;\n  int a[3];\n  a[0 = 1;\n  return y;\n}\n' 'b91_7:int g(int);\nint main(void) {\n  int y = 0;\n  y = 1 2;\n  return y;\n}\n' 'b91_8:int x y;\nint main(void) { return 0; }\n' 'b91_9:int *p q;\nint main(void) { return 0; }\n' 'b91_10:int x, y z;\nint main(void) { return 0; }\n' 'b91_11:int g(int);\nint main(void) {\n  int y = 0;\n  int x z;\n  return y;\n}\n' 'b91_12:struct S { int a; };\nint g(int);\nint main(void) {\n  int y = 0;\n  struct S s t;\n  return y;\n}\n' 'b91_13:int x __attribute__((unused)) = 1;\nint main(void) { return 0; }\n' 'b91_14:struct S { int a; };\nstruct S s;\nint main(void) { return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x91.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "b91_1.c:1: error: expected ';' after top level declarator
b91_2.c:1: error: expected ';' after top level declarator
b91_3.c:1: error: expected ';' after top level declarator
b91_4.c:1: error: expected ';' after top level declarator
b91_5.c: builds
b91_6.c:5: error: expression is not assignable
b91_7.c:4: error: expected ';' after expression
b91_8.c:1: error: expected ';' after top level declarator
b91_9.c:1: error: expected ';' after top level declarator
b91_10.c:1: error: expected ';' after top level declarator
b91_11.c:4: error: expected ';' at end of declaration
b91_12.c:5: error: expected ';' at end of declaration
b91_13.c: builds
b91_14.c: builds"
check "C17: asm after a declarator, a name of the program's under -std=c17, in clang's words, and __asm__ beside it (1.6.91)" "$(for nb in 'c91_1:int x asm("y") = 5;\nint main(void) { return 0; }\n' 'c91_2:int x __asm__("y") = 5;\nint main(void) { return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -std=c17 -c $n.c -o x91.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "c91_1.c:1: error: expected ';' after top level declarator
c91_2.c: builds"
check "GNU C17: asm after a declarator, a keyword under -std=gnu17, as clang takes it (1.6.91)" "$(for nb in 'd91_1:int x asm("y") = 5;\nint main(void) { return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -std=gnu17 -c $n.c -o x91.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "d91_1.c: builds"
check "C++20: a coroutine's promise asked for its members in clang++'s order and at its lines, the suspends, return_void and return_value, unhandled_exception and get_return_object (1.6.91)" "$(for nb in 'e91_1:#include <coroutine>\nstruct Task { struct promise_type {  }; };\nTask count() { co_return; }\nint main() { return 0; }\n' 'e91_2:#include <coroutine>\nstruct Task { struct promise_type { Task get_return_object() { return {}; } std::suspend_never initial_suspend() { return {}; }  }; };\nTask count() { co_return; }\nint main() { return 0; }\n' 'e91_3:#include <coroutine>\nstruct Task { struct promise_type { std::suspend_never initial_suspend() { return {}; } std::suspend_never final_suspend() noexcept { return {}; }  }; };\nTask count() { co_return; }\nint main() { return 0; }\n' 'e91_4:#include <coroutine>\nstruct Task { struct promise_type { Task get_return_object() { return {}; } std::suspend_never initial_suspend() { return {}; } std::suspend_never final_suspend() noexcept { return {}; } void return_void() {}  }; };\nTask count() { co_return; }\nint main() { return 0; }\n' 'e91_5:#include <coroutine>\nstruct Task { struct promise_type { std::suspend_never initial_suspend() { return {}; } std::suspend_never final_suspend() noexcept { return {}; } void return_void() {} void unhandled_exception() {}  }; };\nTask count() { co_return; }\nint main() { return 0; }\n' 'e91_6:#include <coroutine>\nstruct Task { struct promise_type { Task get_return_object() { return {}; } std::suspend_never initial_suspend() { return {}; } std::suspend_never final_suspend() noexcept { return {}; } void unhandled_exception() {}  }; };\nTask count(int n) {\n  int x = n;\n  co_return x;\n}\nint main() { return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -std=c++20 -c $n.cpp -o x91.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "e91_1.cpp:3: error: no member named 'initial_suspend' in 'Task::promise_type'
e91_2.cpp:3: error: no member named 'final_suspend' in 'Task::promise_type'
e91_3.cpp:3: error: no member named 'return_void' in 'Task::promise_type'
e91_4.cpp:3: error: 'promise_type' is required to declare the member 'unhandled_exception()'
e91_5.cpp:3: error: no member named 'get_return_object' in 'Task::promise_type'
e91_6.cpp:5: error: no member named 'return_value' in 'Task::promise_type'"
check "C++: an alignment builtin's operand of a class, its name as written, struct S or S, in clang++'s words (1.6.91)" "$(for nb in 'f91_1:struct S { int a; };\nint main() {\n  struct S s = {1};\n  return __builtin_is_aligned(s, 4);\n}\n' 'f91_2:struct S { int a; };\nint main() {\n  S s = {1};\n  return __builtin_is_aligned(s, 4);\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x91.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "f91_1.cpp:4: error: operand of type 'struct S' where arithmetic or pointer type is required
f91_2.cpp:4: error: operand of type 'S' where arithmetic or pointer type is required"
check "C: a lexical stop at a declaration's places -- after a typedef's name, an attribute, a tag, a star, a comma, a cast and a record's closed body, in a parameter list after (*name), and after a function's declarator -- in clang's words (1.6.91)" "$(for nb in 'g91_1:typedef int T;\nT @x;\nint main(void) { return 0; }\n' 'g91_2:__attribute__((unused)) int @x;\nint main(void) { return 0; }\n' 'g91_3:struct S { int a; } @;\nint main(void) { return 0; }\n' 'g91_4:int x = (int)@;\nint main(void) { return 0; }\n' 'g91_5:struct S { int a; };\nstruct S @s;\nint main(void) { return 0; }\n' 'g91_6:int (*@fp)(void);\nint main(void) { return 0; }\n' 'g91_7:typedef struct { int a; } P;\nP @p;\nint main(void) { return 0; }\n' 'g91_8:int f(int a) {\n  return a;\n}\nint x = f(@);\nint main(void) { return 0; }\n' 'g91_9:int a, @b;\nint main(void) { return 0; }\n' 'g91_10:union U { int a; } @;\nint main(void) { return 0; }\n' 'g91_11:enum E { A } @;\nint main(void) { return 0; }\n' 'g91_12:int x = sizeof(int) @;\nint main(void) { return 0; }\n' 'g91_13:struct S { int a; } s, @t;\nint main(void) { return 0; }\n' 'g91_14:typedef int T;\nT a, @b;\nint main(void) { return 0; }\n' 'g91_15:_Alignas(8) int @x;\nint main(void) { return 0; }\n' 'g91_16:int x = (unsigned long)@;\nint main(void) { return 0; }\n' 'g91_17:int f(void) @;\nint main(void) { return 0; }\n' 'g91_18:int (*fp)(@);\nint main(void) { return 0; }\n' 'g91_19:int *f(@);\nint main(void) { return 0; }\n' 'g91_20:static int f(int a) @\nint main(void) { return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x91.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "g91_1.c:2: error: expected identifier or '('
g91_2.c:1: error: expected identifier or '('
g91_3.c:1: error: expected ';' after struct
g91_4.c:1: error: expected expression
g91_5.c:2: error: expected identifier or '('
g91_6.c:1: error: expected identifier or '('
g91_7.c:2: error: expected identifier or '('
g91_8.c:4: error: expected expression
g91_9.c:1: error: expected identifier or '('
g91_10.c:1: error: expected ';' after union
g91_11.c:1: error: expected ';' after enum
g91_12.c:1: error: expected ';' after top level declarator
g91_13.c:1: error: expected identifier or '('
g91_14.c:2: error: expected identifier or '('
g91_15.c:1: error: expected identifier or '('
g91_16.c:1: error: expected expression
g91_17.c:1: error: expected function body after function declarator
g91_18.c:1: error: expected parameter declarator
g91_19.c:1: error: expected parameter declarator
g91_20.c:1: error: expected function body after function declarator"
check "C: a lexical stop in a block's, a record's and an enumeration's declarations -- a typedef's name, a comma, a bit-field's width, an empty enumerator, a member after a star and a comma, a record's closed body in a record, a parameter list in a block and in a record, a typedef of a pointer to a function -- in clang's words (1.6.91)" "$(for nb in 'h91_1:int main(void) {\n  typedef int T;\n  T @x;\n  return 0;\n}\n' 'h91_2:int main(void) {\n  int a = 1, @b = 2;\n  return a;\n}\n' 'h91_3:struct S { int a : @; };\nint main(void) { return 0; }\n' 'h91_4:enum E { @ };\nint main(void) { return 0; }\n' 'h91_5:enum E { A, @ };\nint main(void) { return 0; }\n' 'h91_6:struct S { int *@p; };\nint main(void) { return 0; }\n' 'h91_7:struct S { int a, @b; };\nint main(void) { return 0; }\n' 'h91_8:struct S { struct T { int a; } @; };\nint main(void) { return 0; }\n' 'h91_9:int main(void) {\n  int f(@);\n  return 0;\n}\n' 'h91_10:int main(void) {\n  int (*fp)(@);\n  return 0;\n}\n' 'h91_11:struct S { int (*fp)(@); };\nint main(void) { return 0; }\n' 'h91_12:typedef int (*F)(void);\nF @fp;\nint main(void) { return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x91.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "h91_1.c:3: error: expected identifier or '('
h91_2.c:2: error: expected identifier or '('
h91_3.c:1: error: expected expression
h91_4.c:1: error: expected identifier
h91_5.c:1: error: expected identifier
h91_6.c:1: error: expected member name or ';' after declaration specifiers
h91_7.c:1: error: expected member name or ';' after declaration specifiers
h91_8.c:1: error: expected ';' after struct
h91_9.c:2: error: expected parameter declarator
h91_10.c:2: error: expected parameter declarator
h91_11.c:1: error: expected parameter declarator
h91_12.c:2: error: expected identifier or '('"
check "C: a lexical stop in a block's statements -- after goto, a postfix step, a dot, a condition, a typedef's object, a group, return (x), do and its while, case, default, break, continue and goto L -- in clang's words (1.6.91)" "$(for nb in 'i91_1:int main(void) {\n  goto @;\n}\n' 'i91_2:int main(void) {\n  int x = 1;\n  x++ @;\n  return 0;\n}\n' 'i91_3:int main(void) {\n  struct S { int a; } s;\n  s.@ = 1;\n  return 0;\n}\n' 'i91_4:int main(void) {\n  int x = 0;\n  while (x) @\n  return 0;\n}\n' 'i91_5:int main(void) {\n  int x = 0;\n  if (x) @\n  return 0;\n}\n' 'i91_6:int main(void) {\n  for (;;) @\n  return 0;\n}\n' 'i91_7:int main(void) {\n  int y = 0;\n  y-- @;\n  return 0;\n}\n' 'i91_8:typedef int T;\nint main(void) {\n  T a = 0;\n  a @;\n  return 0;\n}\n' 'i91_9:int main(void) {\n  int x = 0;\n  switch (x) @\n  return 0;\n}\n' 'i91_10:int main(void) {\n  int x = 0;\n  x = (x) @;\n  return 0;\n}\n' 'i91_11:int main(void) {\n  int *p = 0;\n  *p @;\n  return 0;\n}\n' 'i91_12:int main(void) {\n  int x = 0;\n  return (x) @;\n}\n' 'i91_13:int main(void) {\n  int x = 0;\n  do { } while (x) @\n  return 0;\n}\n' 'i91_14:int main(void) {\n  do { } @\n  return 0;\n}\n' 'i91_15:int main(void) {\n  switch (1) { case 1 @ break; }\n  return 0;\n}\n' 'i91_16:int main(void) {\n  switch (1) { default @ break; }\n  return 0;\n}\n' 'i91_17:int main(void) {\n  for (;;) { break @ }\n}\n' 'i91_18:int main(void) {\n  for (;;) { continue @ }\n}\n' 'i91_19:int main(void) {\n  goto L @\n  L: return 0;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x91.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "i91_1.c:2: error: expected identifier
i91_2.c:3: error: expected ';' after expression
i91_3.c:3: error: expected identifier
i91_4.c:3: error: expected expression
i91_5.c:3: error: expected expression
i91_6.c:2: error: expected expression
i91_7.c:3: error: expected ';' after expression
i91_8.c:4: error: expected ';' after expression
i91_9.c:3: error: expected expression
i91_10.c:3: error: expected ';' after expression
i91_11.c:3: error: expected ';' after expression
i91_12.c:3: error: expected ';' after return statement
i91_13.c:3: error: expected ';' after do/while statement
i91_14.c:2: error: expected 'while' in do/while loop
i91_15.c:2: error: expected ':' after 'case'
i91_16.c:2: error: expected ':' after 'default'
i91_17.c:2: error: expected ';' after break statement
i91_18.c:2: error: expected ';' after continue statement
i91_19.c:2: error: expected ';' after goto statement"
check "C23: a lexical stop after an attribute [[...]] and in an enumeration of a fixed type, in clang's words (1.6.91)" "$(for nb in 'j91_1:[[deprecated]] int @x;\nint main(void) { return 0; }\n' 'j91_2:enum E : int { @ };\nint main(void) { return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -std=c23 -c $n.c -o x91.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "j91_1.c:1: error: expected identifier or '('
j91_2.c:1: error: expected identifier"
check "C++: a lexical stop in clang++'s words -- expected unqualified-id for a declarator and for a member's name, a record's empty member, a parameter list's first read as an initializer out of a record, a tag's name and a reference's as types (1.6.91)" "$(for nb in 'k91_1:int @x;\nint main(void) { return 0; }\n' 'k91_2:struct S { @ };\nint main(void) { return 0; }\n' 'k91_3:int f(@);\nint main(void) { return 0; }\n' 'k91_4:int main(void) {\n  struct S { int a; } s;\n  s.@ = 1;\n  return 0;\n}\n' 'k91_5:int (*fp)(@);\nint main(void) { return 0; }\n' 'k91_6:struct S { int (*fp)(@); };\nint main(void) { return 0; }\n' 'k91_7:typedef int T;\nT @x;\nint main(void) { return 0; }\n' 'k91_8:struct S { int a; };\nS @s;\nint main() { return 0; }\n' 'k91_9:struct S { int a; };\nint main() {\n  S s = {1};\n  s.@ = 2;\n  return 0;\n}\n' 'k91_10:int main() {\n  int y = 0;\n  int &@r = y;\n  return 0;\n}\n' 'k91_11:enum E { A, B };\nE @e;\nint main() { return 0; }\n' 'k91_12:struct S { int a; } s, @t;\nint main(void) { return 0; }\n' 'k91_13:int main(void) {\n  goto @;\n}\n' 'k91_14:struct S { int a; } @;\nint main(void) { return 0; }\n' 'k91_15:int main(void) {\n  int f(@);\n  return 0;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x91.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "k91_1.cpp:1: error: expected unqualified-id
k91_2.cpp:1: error: expected member name or ';' after declaration specifiers
k91_3.cpp:1: error: expected expression
k91_4.cpp:3: error: expected unqualified-id
k91_5.cpp:1: error: expected expression
k91_6.cpp:1: error: expected parameter declarator
k91_7.cpp:2: error: expected unqualified-id
k91_8.cpp:2: error: expected unqualified-id
k91_9.cpp:4: error: expected unqualified-id
k91_10.cpp:3: error: expected unqualified-id
k91_11.cpp:2: error: expected unqualified-id
k91_12.cpp:1: error: expected unqualified-id
k91_13.cpp:2: error: expected identifier
k91_14.cpp:1: error: expected ';' after struct
k91_15.cpp:2: error: expected expression"
check "C: a stopped read after a compound literal's list in a block, after a tag and its object, and after an attribute between a declarator and its value, at the line clang names (1.6.91)" "$(for nb in 'l91_1:struct P { int a, b; };\nint main(void) {\n  struct P p = (struct P){1 2};\n  return p.a;\n}\n' 'l91_2:struct P { int a, b; };\nint main(void) {\n  struct P p;\n  p = (struct P){1, 2};\n  int x = 1 2;\n  return p.a + x;\n}\n' 'l91_3:struct S { int a; };\nint main(void) {\n  struct S s;\n  int x y;\n  return s.a;\n}\n' 'l91_4:int main(void) {\n  int x __attribute__((unused)) = 1;\n  int y = 1 2;\n  return 0;\n}\n' 'l91_5:struct S { int a; };\nstruct S s;\nint x y;\nint main(void) { return 0; }\n' 'l91_6:int g(void);\nint main(void) {\n  int x = (int){3};\n  int y = 1 2;\n  return x + y;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x91.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "l91_1.c:3: error: expected '}'
l91_2.c:5: error: expected ';' at end of declaration
l91_3.c:4: error: expected ';' at end of declaration
l91_4.c:3: error: expected ';' at end of declaration
l91_5.c:3: error: expected ';' after top level declarator
l91_6.c:4: error: expected ';' at end of declaration"
# A RECORD'S MEMBER'S FAULTS AT ITS OWN LINE -- A MEMBER OF VOID, OF AN ARRAY OF VOID OR OF A NEGATIVE SIZE, OF A FUNCTION, OF AN INCOMPLETE
# RECORD, OF AN ABSTRACT CLASS, A MUTABLE CONST ONE, AN ARRAY OF REFERENCES, A BIT-FIELD'S WIDTH AND TYPE, A FLEXIBLE ARRAY MEMBER
# THAT ANOTHER FOLLOWS -- AND AN ARRAY OF NO CONSTANT BOUND WHERE C TAKES NONE, IN CLANG'S WORDS (1.6.90; ccl_member_faults/2,
# ccl_mf_bits/4, cpp_incomplete_members_check/2, cpp_member_line/4, ck_vla_kind/3): each was taken or named at the record's line
check "C: a record's member of void, of an array of void or of a negative size, of a function type and of an incomplete struct, its own record's among them, at the member's line in clang's words (1.6.90)" "$(for nb in 'a90_1:struct M {\n  int a;\n  void v[2];\n};\nint main(void) { return 0; }\n' 'a90_2:struct M {\n  int a;\n  int n[-1];\n};\nint main(void) { return 0; }\n' 'a90_3:struct I;\nstruct M {\n  int a;\n  struct I i;\n};\nint main(void) { return 0; }\n' 'a90_4:struct M {\n  int a;\n  void v;\n};\nint main(void) { return 0; }\n' 'a90_5:struct M {\n  int a;\n  int f(int);\n};\nint main(void) { return 0; }\n' 'a90_6:union U {\n  int a;\n  int n[-2];\n};\nint main(void) { return 0; }\n' 'a90_7:struct I;\nstruct M {\n  int a;\n  struct I arr[2];\n};\nint main(void) { return 0; }\n' 'a90_8:struct M {\n  int a;\n  struct M self;\n};\nint main(void) { return 0; }\n' 'a90_9:struct I;\nstruct M {\n  int a;\n  struct I\n    i;\n};\nint main(void) { return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x90.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "a90_1.c:3: error: array has incomplete element type 'void'
a90_2.c:3: error: 'n' declared as an array with a negative size
a90_3.c:4: error: field has incomplete type 'struct I'
a90_4.c:3: error: field has incomplete type 'void'
a90_5.c:3: error: field 'f' declared as a function
a90_6.c:3: error: 'n' declared as an array with a negative size
a90_7.c:4: error: array has incomplete element type 'struct I'
a90_8.c:3: error: field has incomplete type 'struct M'
a90_9.c:5: error: field has incomplete type 'struct I'"
check "C: a bit-field's negative, zero and too wide widths and its type of no integer, and a flexible array member that another follows, at the member's line in clang's words, and the forms beside them that clang takes (1.6.90)" "$(for nb in 'b90_1:struct M {\n  int a;\n  int b : -1;\n};\nint main(void) { return 0; }\n' 'b90_2:struct M {\n  int a;\n  int b : 33;\n};\nint main(void) { return 0; }\n' 'b90_3:struct M {\n  int a;\n  float b : 3;\n};\nint main(void) { return 0; }\n' 'b90_4:struct M {\n  int a;\n  int b : 0;\n};\nint main(void) { return 0; }\n' 'b90_5:struct M {\n  int a;\n  int f[];\n  int z;\n};\nint main(void) { return 0; }\n' 'b90_6:struct M {\n  int a;\n  char c : 9;\n};\nint main(void) { return 0; }\n' 'b90_7:struct M {\n  int a;\n  int *p : 3;\n};\nint main(void) { return 0; }\n' 'b90_8:enum E { X = 1 };\nstruct M {\n  int a;\n  enum E e : 40;\n};\nint main(void) { return 0; }\n' 'b90_9:struct M {\n  int a;\n  _Bool b : 2;\n};\nint main(void) { return 0; }\n' 'b90_10:struct M {\n  int f[];\n};\nint main(void) { return 0; }\n' 'b90_11:struct F { int n; int f[]; };\nstruct M {\n  int a;\n  struct F f;\n  int z;\n};\nint main(void) { return 0; }\n' 'b90_12:struct M {\n  unsigned a : 3, : 0, b : 5;\n  int c : 1;\n  struct In { int f[2]; int g[]; } *p;\n  char t[];\n};\nunion U { int x : 4; char y; };\nenum E2 { Q = 2 };\nstruct N2 { enum E2 e : 2; _Bool ok : 1; long long w : 64; };\nint main(void) { struct M m; struct N2 n; n.e = Q; m.a = 2; return m.a + n.e - 4; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x90.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "b90_1.c:3: error: bit-field 'b' has negative width (-1)
b90_2.c:3: error: width of bit-field 'b' (33 bits) exceeds the width of its type (32 bits)
b90_3.c:3: error: bit-field 'b' has non-integral type 'float'
b90_4.c:3: error: named bit-field 'b' has zero width
b90_5.c:3: error: flexible array member 'f' with type 'int[]' is not at the end of struct
b90_6.c:3: error: width of bit-field 'c' (9 bits) exceeds the width of its type (8 bits)
b90_7.c:3: error: bit-field 'p' has non-integral type 'int *'
b90_8.c:4: error: width of bit-field 'e' (40 bits) exceeds the width of its type (32 bits)
b90_9.c:3: error: width of bit-field 'b' (2 bits) exceeds the width of its type (1 bit)
b90_10.c: builds
b90_11.c: builds
b90_12.c: builds"
check "C++: a member of an abstract class and of an incomplete class, a mutable const member, an array of references, of void and of a negative size, at the member's line in clang++'s words, and the forms beside them that clang++ takes (1.6.90)" "$(for nb in 'c90_1:struct A { virtual void f() = 0; };\nstruct M {\n  int a;\n  A x;\n};\nint main() { return 0; }\n' 'c90_2:struct M {\n  int a;\n  mutable const int c;\n};\nint main() { return 0; }\n' 'c90_3:struct M {\n  int a;\n  int n[-1];\n};\nint main() { return 0; }\n' 'c90_4:struct I;\nstruct M {\n  int a;\n  I i;\n};\nint main() { return 0; }\n' 'c90_5:struct M {\n  int a;\n  void v;\n};\nint main() { return 0; }\n' 'c90_6:struct M {\n  int a;\n  int &r[2];\n};\nint main() { return 0; }\n' 'c90_7:struct M {\n  struct In { int x; };\n  In in;\n  int a;\n};\ntemplate <class T> struct V { T t; V *next; };\nstruct I;\nstruct K { I *p; static I s; V<int> v; M m[2]; };\nstruct I { int z; };\nstruct Q { I i; };\nint main() { K k; Q q; q.i.z = 1; k.v.t = 2; return q.i.z + k.v.t - 3; }\n' 'c90_8:struct I;\nstruct M {\n  int a;\n  I arr[2];\n};\nint main() { return 0; }\n' 'c90_9:struct I;\nstruct M {\n  int a;\n  static I s;\n  mutable int k;\n  int &r;\n};\nint main() { return 0; }\n' 'c90_10:class I;\nclass M {\npublic:\n  int a;\n  I i;\n};\nint main() { return 0; }\n' 'c90_11:struct B { int b; };\nstruct I;\nstruct M : B {\n  int a;\n  I i;\n};\nint main() { return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x90.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "c90_1.cpp:4: error: field type 'A' is an abstract class
c90_2.cpp:3: error: 'mutable' and 'const' cannot be mixed
c90_3.cpp:3: error: 'n' declared as an array with a negative size
c90_4.cpp:4: error: field has incomplete type 'I'
c90_5.cpp:3: error: field has incomplete type 'void'
c90_6.cpp:3: error: 'r' declared as array of references of type 'int &'
c90_7.cpp: builds
c90_8.cpp:4: error: field has incomplete type 'I'
c90_9.cpp: builds
c90_10.cpp:5: error: field has incomplete type 'I'
c90_11.cpp:5: error: field has incomplete type 'I'"
check "C: an array of no constant bound at file scope, a pointer to one there, a block's static and extern one, a record's member of one and an initialized one, in clang's words, and the forms beside them that clang folds (1.6.90)" "$(for nb in 'd90_1:int n = 3;\nint a[n];\nint main(void) { return 0; }\n' 'd90_2:int f(void);\nint a[f()];\nint main(void) { return 0; }\n' 'd90_3:int main(int argc, char **argv) {\n  static int a[argc];\n  return a[0];\n}\n' 'd90_4:int main(int argc, char **argv) {\n  struct S { int k; int a[argc]; } s;\n  return s.k;\n}\n' 'd90_5:int main(int argc, char **argv) {\n  extern int a[argc];\n  return 0;\n}\n' 'd90_6:int n = 4;\ntypedef int T[n];\nint main(void) { return 0; }\n' 'd90_7:int z[__builtin_clz(0u) + 1];\nint main(void) { return 0; }\n' 'd90_8:int n = 3;\nint (*p)[n];\nint main(void) { return 0; }\n' 'd90_9:int n = 3;\nstatic int a[n];\nint main(void) { return 0; }\n' 'd90_10:int main(int argc, char **argv) {\n  int a[argc] = {0};\n  return a[0];\n}\n' 'd90_11:const int k = 3;\nint a[k];\nint main(void) { return 0; }\n' 'd90_12:int main(int argc, char **argv) {\n  int a[argc];\n  a[0] = 1;\n  return a[0] - 1;\n}\n' 'd90_13:int main(void) {\n  const int k = 3;\n  static int a[k];\n  return a[0];\n}\n' 'd90_14:int x;\nint a[sizeof(x) + sizeof(int[2])];\nenum { K = 4 };\nint b[K * 2];\nint c[(int)(2.5 * 2)];\nint main(void) { return sizeof a + sizeof b + sizeof c > 0 ? 0 : 1; }\n' 'd90_15:struct S { int n; };\nint main(int argc, char **argv) {\n  int k = argc;\n  struct T { int a[sizeof(k)]; } t;\n  return t.a[0] * 0;\n}\n' 'd90_16:int main(void) {\n  const int k = 3;\n  struct T { int a[k]; } t;\n  t.a[0] = 0;\n  return t.a[0];\n}\n' 'd90_17:const double k = 1.5;\nint a[(int)(k * 2)];\nint main(void) { return (int)sizeof a / 4 - 3; }\n' 'd90_18:const double k = 1.5;\nint g;\nint a[(int)(k * 2) + sizeof(g)];\nint main(void) { return (int)sizeof a / 4 - 7; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x90.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "d90_1.c:2: error: variable length array declaration not allowed at file scope
d90_2.c:2: error: variable length array declaration not allowed at file scope
d90_3.c:2: error: variable length array declaration cannot have 'static' storage duration
d90_4.c:2: error: fields must have a constant size: 'variable length array in structure' extension will never be supported
d90_5.c:2: error: variable length array declaration cannot have 'extern' linkage
d90_6.c:2: error: variable length array declaration not allowed at file scope
d90_7.c:1: error: variable length array declaration not allowed at file scope
d90_8.c:2: error: variably modified type declaration not allowed at file scope
d90_9.c:2: error: variable length array declaration not allowed at file scope
d90_10.c:2: error: variable-sized object may not be initialized
d90_11.c: builds
d90_12.c: builds
d90_13.c: builds
d90_14.c: builds
d90_15.c: builds
d90_16.c: builds
d90_17.c: builds
d90_18.c: builds"
# AN ELSE'S, A POSTFIX STEP'S AND AN ASSIGNMENT'S STOPS, AN #IF'S AND AN #ELIF'S NUMBERS WHERE THE RUN READS THEM,
# THE BIT COUNTS OVER THEIR PARAMETER'S TYPE AND THEIR OPERANDS' WORDS, AN ELABORATED NAME WITH A SCOPE, C++17'S PARENTHESIZED
# AGGREGATE AND A REFERENCE MEMBER BOUND TO A TEMPORARY, IN CLANG'S WORDS (1.6.89; dr_syn_postfix/2, pp_cond_nums/2,
# pp_elif_asked/2, ccl_bit_fold/4, ir_bitg_operands/3, ir_operand_aka/4, cpp_spec_key/2, cpp_paren_agg_early/3,
# cpp_ref_member_temps/3): each was taken, counted over the operand's own width, `not lowered yet' or a type error
check "C: an else's, a postfix step's and an assignment's stops on a later line, and an #if's or an #elif's number and empty condition where the run reads them, in clang's words, and the forms beside them that clang takes (1.6.89)" "$(for nb in 'a89_1:int g(int);\nint main(void) {\n  int x = 1;\n  if (x) g(1)\n  else g(2);\n  return 0;\n}\n' 'a89_2:int main(void) {\n  int x = 1;\n  while (x) x--\n  return x;\n}\n' 'a89_3:int main(void) {\n  int a = 1, b = 2;\n  a = b\n  b = a;\n  return a;\n}\n' 'a89_4:int main(void) {\n  int x = 1, y = 0;\n  x++\n  y = x;\n  return y;\n}\n' 'a89_5:int main(void) {\n  int x = 1;\n  if (x) x = 2\n  else x = 3;\n  return x;\n}\n' 'a89_6:#if 0 && 08\n#endif\nint main(void) { return 0; }\n' 'a89_7:#if 0\n#if 08\n#endif\n#endif\nint main(void) { return 0; }\n' 'a89_8:#if 1 || 0x\n#endif\nint main(void) { return 0; }\n' 'a89_9:#if 0\n#elif 1 && 09\n#endif\nint main(void) { return 0; }\n' 'a89_10:#if 0\n#elif\n#endif\nint main(void) { return 0; }\n' 'a89_11:#if 1\n#elif\n#endif\nint main(void) { return 0; }\n' 'a89_12:#if 0\n#line 0\n#endif\nint main(void) { return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x89.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "a89_1.c:4: error: expected ';' after expression
a89_2.c:3: error: expected ';' after expression
a89_3.c:3: error: expected ';' after expression
a89_4.c:3: error: expected ';' after expression
a89_5.c:3: error: expected ';' after expression
a89_6.c:1: error: invalid digit '8' in octal constant
a89_7.c: builds
a89_8.c:1: error: invalid suffix 'x' on integer constant
a89_9.c:2: error: invalid digit '9' in octal constant
a89_10.c:2: error: expected value in expression
a89_11.c: builds
a89_12.c: builds"
check "C: the bit counts over their parameter's type, folded in a constant, and a generic form's operands, a record's and a typedef's in their words, in clang's words, and the forms beside them that clang takes (1.6.89)" "$(for nb in 'b89_1:int f(int x) { return __builtin_popcountg(x); }\n' 'b89_2:struct S { int a; };\nint f(struct S s) { return __builtin_clzg(s); }\n' 'b89_3:int f(int *p) { return __builtin_ctz(p); }\n' 'b89_4:int f(double d) { return __builtin_popcount(d) + __builtin_clzg(1u, (short)1); }\nint g(_Bool b) { return __builtin_popcountg(b); }\n' 'b89_5:int a[__builtin_popcount(0xFFFFFFFFFFLL)];\nint b[__builtin_clz((unsigned char)1)];\n_Static_assert(sizeof a == 32 * sizeof(int), "pop");\n_Static_assert(sizeof b == 31 * sizeof(int), "clz");\nint c[__builtin_ffs(8)]; int d[__builtin_parity(7u) + 1]; int e[__builtin_clrsb(1)]; int h[__builtin_ctzg(0u, 5)];\n_Static_assert(sizeof c == 16 && sizeof d == 8 && sizeof e == 120 && sizeof h == 20, "folds");\n' 'b89_6:struct S { int a; };\nint f(const struct S s) { return __builtin_ctzl(s); }\n' 'b89_7:int f(float x) { return __builtin_clzg(x); }\n' 'b89_8:int f(char c) { return __builtin_popcountg(c); }\n' 'b89_9:typedef long L;\nint f(unsigned u, const L l) { return __builtin_clzg(u, l); }\n' 'b89_10:int f(unsigned x) { return __builtin_clzg(x, 1.5); }\n' 'b89_11:enum G { X = -1 };\nint f(enum G e) { return __builtin_popcountg(e); }\n' 'b89_12:enum E { A = 1 };\nint f(enum E e) { return __builtin_popcountg(e); }\n' 'b89_13:struct S { int a; };\ntypedef struct S T;\nint f(T t) { return __builtin_popcount(t); }\n' 'b89_14:struct S { int a; };\ntypedef struct S T;\nint f(T t) { return __builtin_popcountg(t); }\n' 'b89_15:typedef int I;\nint f(const I x) { return __builtin_ctzg(x); }\n' 'b89_16:struct S { int a; };\nint main(void) {\n  struct S s = {1};\n  return __builtin_popcount(s);\n}\n' 'b89_17:int g(void) { return __builtin_popcountg(1); }\n' 'b89_18:int f(void) { return __builtin_popcount((int *)0); }\n' 'b89_19:int f(unsigned x, _BitInt(16) b) { return __builtin_clzg(x, b); }\n' 'b89_20:const double k = 1.5;\nconst float kf = 2.5f;\nint a[(int)(k * 2)];\nint main(void) { return (int)(k * 2) + (int)kf - 5 + (int)sizeof a / 4 - 3; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x89.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "b89_1.c:1: error: 1st argument must be a scalar unsigned integer type (was 'int')
b89_2.c:2: error: 1st argument must be a scalar unsigned integer type (was 'struct S')
b89_3.c:1: error: incompatible pointer to integer conversion passing 'int *' to parameter of type 'unsigned int' [-Wint-conversion]
b89_4.c: builds
b89_5.c: builds
b89_6.c:2: error: passing 'const struct S' to parameter of incompatible type 'unsigned long'
b89_7.c:1: error: 1st argument must be a scalar unsigned integer type (was 'float')
b89_8.c:1: error: 1st argument must be a scalar unsigned integer type (was 'char')
b89_9.c:2: error: 2nd argument must be a scalar 'int' type (was 'L' (aka 'long'))
b89_10.c:1: error: 2nd argument must be a scalar 'int' type (was 'double')
b89_11.c:2: error: 1st argument must be a scalar unsigned integer type (was 'enum G')
b89_12.c: builds
b89_13.c:3: error: passing 'T' (aka 'struct S') to parameter of incompatible type 'unsigned int'
b89_14.c:3: error: 1st argument must be a scalar unsigned integer type (was 'T' (aka 'struct S'))
b89_15.c:2: error: 1st argument must be a scalar unsigned integer type (was 'I' (aka 'int'))
b89_16.c:4: error: passing 'struct S' to parameter of incompatible type 'unsigned int'
b89_17.c:1: error: 1st argument must be a scalar unsigned integer type (was 'int')
b89_18.c:1: error: incompatible pointer to integer conversion passing 'int *' to parameter of type 'unsigned int' [-Wint-conversion]
b89_19.c:1: error: 2nd argument must be a scalar 'int' type (was '_BitInt(16)')
b89_20.c: builds"
check "C++: the bit counts over their parameter's type, folded in a constant, and their operands' words, a record's as written, a typedef's and a scoped enumeration's, and a constexpr function's counts, in clang++'s words (1.6.89)" "$(for nb in 'c89_1:struct S { int a; };\nint main() {\n  struct S s;\n  return __builtin_popcount(s);\n}\n' 'c89_2:struct S { int a; };\nint main() {\n  S s;\n  return __builtin_popcount(s);\n}\n' 'c89_3:int f(int x) { return __builtin_popcountg(x); }\n' 'c89_4:struct S { int a; };\nint f(struct S s) { return __builtin_clzg(s); }\n' 'c89_5:int f(int *p) { return __builtin_ctz(p); }\n' 'c89_6:int a[__builtin_popcount(0xFFFFFFFFFFLL)];\nstatic_assert(sizeof a == 32 * sizeof(int), "pop");\nconstexpr int b = __builtin_clz((unsigned char)1) + __builtin_ffsll(1LL << 50);\nstatic_assert(b == 82, "clz");\n' 'c89_7:struct S { int a; };\ntypedef struct S T;\nint f(T t) { return __builtin_popcount(t); }\n' 'c89_8:struct S { int a; };\nint f(const S s) { return __builtin_clzl(s); }\n' 'c89_9:union U { int a; };\nint f(union U u) { return __builtin_ctz(u); }\n' 'c89_10:class C { public: int a; };\nint f(class C c) { return __builtin_ctzg(c); }\n' 'c89_11:struct S { int a; };\nS g();\nint f() { return __builtin_popcountg(g()); }\n' 'c89_12:enum G { X = -1 };\nint f(enum G e) { return __builtin_popcountg(e); }\n' 'c89_13:namespace n { struct S { int a; }; }\nint f(n::S s) { return __builtin_popcount(s); }\n' 'c89_14:enum class K : unsigned { X = 1 };\nint f(K k) { return __builtin_popcountg(k); }\n' 'c89_15:constexpr int f(unsigned char c) { return __builtin_clz(c) + __builtin_popcount(0xFFFFFFFFFFLL + c - 1); }\nstatic_assert(f(1) == 63, "clz");\nint main() { return f(1) - 63; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x89.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "c89_1.cpp:4: error: no viable conversion from 'struct S' to 'unsigned int'
c89_2.cpp:4: error: no viable conversion from 'S' to 'unsigned int'
c89_3.cpp:1: error: 1st argument must be a scalar unsigned integer type (was 'int')
c89_4.cpp:2: error: 1st argument must be a scalar unsigned integer type (was 'struct S')
c89_5.cpp:1: error: cannot initialize a parameter of type 'unsigned int' with an lvalue of type 'int *'
c89_6.cpp: builds
c89_7.cpp:3: error: no viable conversion from 'T' (aka 'struct S') to 'unsigned int'
c89_8.cpp:2: error: no viable conversion from 'const S' to 'unsigned long'
c89_9.cpp:2: error: no viable conversion from 'union U' to 'unsigned int'
c89_10.cpp:2: error: 1st argument must be a scalar unsigned integer type (was 'class C')
c89_11.cpp:3: error: 1st argument must be a scalar unsigned integer type (was 'S')
c89_12.cpp:2: error: 1st argument must be a scalar unsigned integer type (was 'enum G')
c89_13.cpp:2: error: no viable conversion from 'n::S' to 'unsigned int'
c89_14.cpp:2: error: 1st argument must be a scalar unsigned integer type (was 'K')
c89_15.cpp: builds"
check "C++: an elaborated name with a scope, struct n::S, union n::U and enum n::E, names the type of its bare name in a parameter, a result, a member, a block and an overload, as clang++ takes it (1.6.89)" "$(for nb in 'd89_1:namespace n { struct S { int a; }; }\nint f(struct n::S s) { return s.a; }\nint main() { struct n::S s = {3}; return f(s) - 3; }\n' 'd89_2:namespace n { struct S { int a; }; }\nint f(struct n::S *p, const struct n::S &r) { return p->a + r.a; }\nint main() { n::S s = {1}; return f(&s, s) - 2; }\n' 'd89_3:namespace n { union U { int i; float f; }; }\nint f(union n::U u) { return u.i; }\nint main() { n::U u; u.i = 0; return f(u); }\n' 'd89_4:namespace n { enum E { A = 3, B }; enum class K { X = 7 }; }\nint f(enum n::E e) { return e; }\nint g(enum n::K k) { return (int)k; }\nint main() { enum n::E e = n::A; return f(e) + g(n::K::X) - 10; }\n' 'd89_5:namespace n { struct S { int a; }; class C { public: int c; }; }\nstruct H { struct n::S m; class n::C *pc; };\nstruct n::S mk(int v) { struct n::S s = {v}; return s; }\nint main() { n::C c; c.c = 1; H h = {mk(2), &c}; return h.m.a + h.pc->c - 3; }\n' 'd89_6:namespace n { struct S { int a; }; }\nint f(struct n::S s) { return s.a + 1; }\nint f(int x) { return x; }\nint main() { n::S s = {1}; return f(s) + f(2) - 4; }\n' 'd89_7:namespace n { struct S { int a; }; }\nint f(struct n::S s) { return s.b; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x89.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "d89_1.cpp: builds
d89_2.cpp: builds
d89_3.cpp: builds
d89_4.cpp: builds
d89_5.cpp: builds
d89_6.cpp: builds
d89_7.cpp:2: error: no member named 'b' in 'n::S'"
check "C++: an else's and a postfix step's stops, a constexpr double narrowed in a braced list, C++17's parenthesized aggregate, and a reference member bound to a temporary, in clang++'s words, and the forms beside them that clang++ takes (1.6.89)" "$(for nb in 'e89_1:int g(int);\nint main() {\n  int x = 1;\n  if (x) g(1)\n  else g(2);\n  return 0;\n}\n' 'e89_2:int main() {\n  int x = 1, y = 0;\n  x++\n  y = x;\n  return y;\n}\n' 'e89_3:constexpr double big = 1e300;\nint main() {\n  float f{big};\n  return (int) f;\n}\n' 'e89_4:constexpr double cd = 1.5;\nint main() {\n  float f{cd};\n  return (int) f - 1;\n}\n' 'e89_5:struct B { int a; double b; };\nint main() {\n  B b(1, 2.5);\n  return b.a - 1;\n}\n' 'e89_6:struct B { int a; double b; };\nB g(1, 2.5);\nint main() { return g.a - 1; }\n' 'e89_7:struct Q { int a; int b[2]; };\nint main() {\n  Q q(3, {4, 5});\n  return q.a;\n}\n' 'e89_8:struct B { int a; double b; };\nint main() {\n  B b{1, 2.5};\n  B c(b);\n  return c.a - 1;\n}\n' 'e89_9:struct R { const int &c; R() : c{7} {} };\nint main() { R r; return 0; }\n' 'e89_10:struct R { const int &c; R() : c(7) {} };\nint main() { R r; return 0; }\n' 'e89_11:struct R { const double &c; R() : c{1.5 + 2} {} };\nint main() { R r; return 0; }\n' 'e89_12:int g = 3;\nstruct R { const int &c; R() : c(g) {} };\nint main() { R r; return r.c - 3; }\n' 'e89_13:const double kd = 2.5;\nint main() {\n  float f{kd};\n  return (int) f;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x89.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "e89_1.cpp:4: error: expected ';' after expression
e89_2.cpp:3: error: expected ';' after expression
e89_3.cpp:3: error: constant expression evaluates to 1.000000e+300 which cannot be narrowed to type 'float' [-Wc++11-narrowing]
e89_4.cpp: builds
e89_5.cpp:3: error: no matching constructor for initialization of 'B'
e89_6.cpp:2: error: no matching constructor for initialization of 'B'
e89_7.cpp:3: error: no matching constructor for initialization of 'Q'
e89_8.cpp: builds
e89_9.cpp:1: error: reference member 'c' binds to a temporary object whose lifetime would be shorter than the lifetime of the constructed object
e89_10.cpp:1: error: reference member 'c' binds to a temporary object whose lifetime would be shorter than the lifetime of the constructed object
e89_11.cpp:1: error: reference member 'c' binds to a temporary object whose lifetime would be shorter than the lifetime of the constructed object
e89_12.cpp: builds
e89_13.cpp:3: error: non-constant-expression cannot be narrowed from type 'double' to 'float' in initializer list [-Wc++11-narrowing]"
check "C++20: the parenthesized aggregate that C++17 refuses, as clang++ -std=c++20 takes it (1.6.89)" "$(for nb in 'f89_1:struct B { int a; double b; };\nint main() {\n  B b(1, 2.5);\n  return b.a - 1;\n}\n' 'f89_2:struct Q { int a; int b[2]; };\nQ g(3, {4, 5});\nint main() { return g.a - 3; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -std=c++20 -c $n.cpp -o x89.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "f89_1.cpp: builds
f89_2.cpp: builds"
# A MEMBER OF AN ANONYMOUS STRUCT OR UNION THAT REDECLARES THE RECORD'S, A MEMBER DECLARED TWICE AT ITS NAME'S LINE,
# A DO'S, A CASE'S, A DEFAULT'S, A DECLARATION'S AND A CONDITION'S STOPS, AND AN OVERRIDE OVER A TEMPLATE-ID'S BASE, IN CLANG'S
# WORDS (1.6.88; ccl_member_anon_dups/5, ccl_member_line/3, dr_syn_side_at/7, dr_syn_cond_end/4, cpp_base_known/2): each was
# taken, named at the declaration's first line or a syntax error; an uninstantiated template's override over a dependent base,
# a functional cast's braces in a condition and an override of a template-id's virtual build
check "C: a member of an anonymous struct or union that redeclares the record's, a member declared twice at its name's line, and a do's, a case's, a default's, a declaration's and a condition's stops, in clang's words (1.6.88)" "$(for nb in 'y88_1:struct S { int a; struct { int a; }; };\nint main(void) { return 0; }\n' 'y88_2:struct S { int a;\n  double b,\n    a;\n};\nint main(void) { return 0; }\n' 'y88_3:struct S { int a; union { int a; }; };\nint main(void) { return 0; }\n' 'y88_4:struct S { int b; struct { int c; struct { int b; }; }; };\nint main(void) { return 0; }\n' 'y88_5:struct S { struct { int a; }; int a; };\nint main(void) { return 0; }\n' 'y88_6:struct S {\n  int a;\n  union {\n    int b;\n    int a;\n  };\n};\nint main(void) { return 0; }\n' 'y88_7:struct S { int a; struct { int b; } in; struct { int a; } in2; };\nint main(void) { return 0; }\n' 'y88_8:int main(void) {\n  int x = 1;\n  do { x--; } while (x)\n  return x;\n}\n' 'y88_9:int main(void) {\n  int x = 1, y = 2;\n  x = 1 y = 2;\n  return x + y;\n}\n' 'y88_10:int main(void) {\n  int = 3;\n  return 0;\n}\n' 'y88_11:int main(void) {\n  int x = 1;\n  switch (x) { case 1 x = 2; break; }\n  return x;\n}\n' 'y88_12:int main(void) {\n  int x = 1;\n  switch (x) { default x = 2; }\n  return x;\n}\n' 'y88_13:int main(void) {\n  int x = 1;\n  if (x {\n    x = 2;\n  }\n  return x;\n}\n' 'y88_14:int main(void) {\n  int x = 3;\n  while (x {\n    x--;\n  }\n  for (int i = 0; i < 3 {\n  }\n  return x;\n}\n' 'y88_15:int main(void) {\n  int x = 2;\n  do x = x - 1\n  while (x);\n  return x;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x88.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "y88_1.c:1: error: member of anonymous struct redeclares 'a'
y88_2.c:3: error: duplicate member 'a'
y88_3.c:1: error: member of anonymous union redeclares 'a'
y88_4.c:1: error: member of anonymous struct redeclares 'b'
y88_5.c:1: error: duplicate member 'a'
y88_6.c:5: error: member of anonymous union redeclares 'a'
y88_7.c: builds
y88_8.c:3: error: expected ';' after do/while statement
y88_9.c:3: error: expected ';' after expression
y88_10.c:2: error: expected identifier or '('
y88_11.c:3: error: expected ':' after 'case'
y88_12.c:3: error: expected ':' after 'default'
y88_13.c:3: error: expected ')'
y88_14.c:3: error: expected ')'
y88_15.c:3: error: expected ';' after expression"
check "C++: an anonymous union's member, a declaration's lost name, a do's and a condition's stops, and an override over a template-id's base, in clang++'s words, and the forms beside them that clang++ takes (1.6.88)" "$(for nb in 'z88_1:struct S { int a; union { int a; }; };\nint main() { return 0; }\n' 'z88_2:int main() {\n  int = 3;\n  return 0;\n}\n' 'z88_3:int main() {\n  int x = 1;\n  do { x--; } while (x)\n  return x;\n}\n' 'z88_4:int main() {\n  int x = 1;\n  if (x {\n    x = 2;\n  }\n  return x;\n}\n' 'z88_5:struct S { int v; bool ok() const { return v > 0; } };\nint main() {\n  int x = 1;\n  if (S{1}.ok()) { x = 2; }\n  while (S{0}.ok()) { x = 3; }\n  x = x +;\n  return x;\n}\n' 'z88_6:template <class T> struct B { T t{}; };\nstruct D : B<int> { int g() override { return 1; } };\nint main() { return 0; }\n' 'z88_7:template <class T> struct B { T t{}; virtual int g() { return 1; } };\nstruct D : B<int> { int g() override { return 2; } };\nint main() { D d; B<int> &b = d; return b.g() - 2; }\n' 'z88_8:template <class T> struct B { T t{}; };\ntemplate <class U> struct E : B<U> { int h() override { return 1; } };\nint main() { return 0; }\n' 'z88_9:extern "C" int f(int x) {\n  return x +;\n}\nint main() { return 0; }\n' 'z88_10:int f(int a) { return a; }\nint main() {\n  int x = 1;\n  if (f(x) {\n    x = 2;\n  }\n  return x;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x88.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "z88_1.cpp:1: error: member of anonymous union redeclares 'a'
z88_2.cpp:2: error: expected unqualified-id
z88_3.cpp:3: error: expected ';' after do/while statement
z88_4.cpp:3: error: expected ')'
z88_5.cpp:6: error: expected expression
z88_6.cpp:2: error: only virtual member functions can be marked 'override'
z88_7.cpp: builds
z88_8.cpp: builds
z88_9.cpp:2: error: expected expression
z88_10.cpp:4: error: expected ')'"
# A STATEMENT'S AND A DEFINITION'S MISSING `;', VALUES SIDE BY SIDE IN A RECORD AND AN ENUMERATION, A `;' THAT CUTS A
# PARENTHESIS, IN CLANG'S WORDS (1.6.87; dr_syn_side/7, dr_syn_brace_kind/4, ccl_after_def/4, ccl_member_end//0): each was
# a syntax error, `expected '}'' or `expected ')'', or the program built; and the braced lists, the lambdas, the compound
# literals and the member functions beside them pass the walk, and C's last member with no `;' builds
check "C: a statement's and a definition's missing ';', values side by side in a record and an enumeration, a ';' that cuts a parenthesis, in clang's words, and the forms beside them that clang takes (1.6.87)" "$(for nb in 's87_1:int printf(const char *, ...);\nint main(void) {\n  printf("a")\n  return 0;\n}\n' 's87_2:struct S { int a; }\nint main(void) { return 0; }\n' 's87_3:enum E { A, B }\nint main(void) { return A; }\n' 's87_4:union U { int a; float f; }\nstatic int g;\nint main(void) { return g; }\n' 's87_5:struct S { int a; }\ntypedef int T;\nint main(void) { return 0; }\n' 's87_6:int main(void) {\n  struct S { int a; }\n  int x = 1;\n  return x;\n}\n' 's87_7:struct S { int a int b; };\nint main(void) { return 0; }\n' 's87_8:enum E { A B };\nint main(void) { return 0; }\n' 's87_9:typedef struct { int a; } T\nint main(void) { return 0; }\n' 's87_10:int h(;\nint main(void) { return 0; }\n' 's87_11:int g(int);\nint main(void) {\n  g(;\n  return 0;\n}\n' 's87_12:struct P { int x, y; };\nint f(struct P p) { return p.x; }\nint main(void) {\n  int a[] = {1, 2};\n  int r = f((struct P){3, 4}) + a[0];\n  struct P q = {.x = 5, .y = 6};\n  r = r + q.x + ((struct P){7, 8}).y;\n  if (r) { r = 0; }\n  r = r *;\n  return r;\n}\n' 's87_13:int main(void) {\n  int k = 2;\n  int j = k\n' 's87_14:struct S { int a; int b } s = {1, 2};\nint main(void) { return s.a + s.b - 3; }\n' 's87_15:struct S { int a; struct { int b } in; } s = {1, {2}};\nint main(void) { return s.a + s.in.b - 3; }\n' 's87_16:enum E { A, B = 2, C };\nstruct T { int a; struct { int b; } in; };\nint main(void) {\n  struct T t = {1, {2}};\n  int k = A + C + t.in.b;\n  k = (k)\n  return k;\n}\n' 's87_17:int f(int x) { return x; }\nint main(void) {\n  int y = f(1)\n  int z = 2;\n  return y + z;\n}\n' 's87_18:int f(int x) { return x; }\nint main(void) {\n  _Alignas(8)\n  int y = f(1);\n  f(y)\n  return 0;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x87.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "s87_1.c:3: error: expected ';' after expression
s87_2.c:1: error: expected ';' after struct
s87_3.c:1: error: expected ';' after enum
s87_4.c:1: error: expected ';' after union
s87_5.c:1: error: expected ';' after struct
s87_6.c:2: error: expected ';' after struct
s87_7.c:1: error: expected ';' at end of declaration list
s87_8.c:1: error: missing ',' between enumerators
s87_9.c:1: error: expected ';' after top level declarator
s87_10.c:1: error: expected parameter declarator
s87_11.c:3: error: expected expression
s87_12.c:9: error: expected expression
s87_13.c:3: error: expected ';' at end of declaration
s87_14.c: builds
s87_15.c: builds
s87_16.c:6: error: expected ';' after expression
s87_17.c:3: error: expected ';' at end of declaration
s87_18.c:5: error: expected ';' after expression"
check "C++: a statement's and a definition's missing ';' and a ';' that cuts a parenthesis, in clang++'s words, beside braced lists, lambdas, member functions and if constexpr (1.6.87)" "$(for nb in 't87_1:struct S { int a } s;\nint main() { return s.a; }\n' 't87_2:struct S { int a; }\nint main() { return 0; }\n' 't87_3:struct bar { struct foo { int a; } };\nint main() { return 0; }\n' 't87_4:class C { int a; }\nint main() { return 0; }\n' 't87_5:enum class E { A }\nint main() { return 0; }\n' 't87_6:struct S { int h(; };\nint main() { return 0; }\n' 't87_7:struct P { int x, y; };\nint f(P p) { return p.x; }\nint main() {\n  P p{1, 2};\n  int a[2]{3, 4};\n  int *n = new int[2]{5, 6};\n  auto g = [] { return 1; };\n  auto h = [&](int z) { return z + p.x; };\n  int r = f({7, 8}) + g() + h(1) + a[0] + n[0];\n  delete[] n;\n  r = r +;\n  return r;\n}\n' 't87_8:struct Q { int a; int b; };\nauto mk() -> Q { return {1, 2}; }\nnamespace N { int v{3}; }\nstruct R final { int c{4}; };\nint main() {\n  Q q = mk();\n  R r;\n  int x = q.a + N::v + r.c\n  return x;\n}\n' 't87_9:struct S {\n  int a = 1;\n  int f() const noexcept { return a; }\n  S() : a{2} {}\n};\nint main() {\n  S s;\n  if constexpr (sizeof(int) == 4) { s.a = 3; }\n  return s.f() +;\n}\n' 't87_10:struct S { bool operator!() const; };\nstruct T : S { using S::operator!; int f() { return !; } };\nint main() { return 0; }\n' 't87_11:int f(int x) { return x; }\nint main() {\n  if constexpr (sizeof(int) == 4)\n    return f(1);\n  f(2)\n  return 0;\n}\n' 't87_12:struct S {\n  int f() const\n  { return 1; }\n  int g()\n  { return 2; }\n  int h(;\n};\nint main() { return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x87.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "t87_1.cpp:1: error: expected ';' at end of declaration list
t87_2.cpp:1: error: expected ';' after struct
t87_3.cpp:1: error: expected ';' after struct
t87_4.cpp:1: error: expected ';' after class
t87_5.cpp:1: error: expected ';' after enum
t87_6.cpp:1: error: expected parameter declarator
t87_7.cpp:11: error: expected expression
t87_8.cpp:8: error: expected ';' at end of declaration
t87_9.cpp:9: error: expected expression
t87_10.cpp:2: error: expected expression
t87_11.cpp:5: error: expected ';' after expression
t87_12.cpp:6: error: expected parameter declarator"
check "C: a statement's end, a for's specifier, an initializer's and a block's missing '}', an extraneous '}', an else first and an if with no '(', in clang's words (1.6.87)" "$(for nb in 'w87_1:int main(void) {\n  int x = 1\n  int y = 2;\n  return x + y;\n}\n' 'w87_2:int main(void) {\n  int x = 1;\n  x = 2\n  return x;\n}\n' 'w87_3:int main(void) {\n  int x = 1;\n  if (x) {\n    x = 2;\n  return x;\n}\n' 'w87_4:int main(void) {\n  return 0;\n}\n}\n' 'w87_5:int g(void) { return 1 }\nint main(void) { return g(); }\n' 'w87_6:int main(void) {\n  int x;\n  x = 3\n  x++;\n  return x;\n}\n' 'w87_7:int main(void) {\n  for (int i = 0; i < 3 i++) {}\n  return 0;\n}\n' 'w87_8:int main(void) {\n  int a[3] = {1, 2 3};\n  return a[0];\n}\n' 'w87_9:int main(void) {\n  else return 1;\n  return 0;\n}\n' 'w87_10:int main(void) {\n  int x = 1;\n  if x > 0 return 1;\n  return 0;\n}\n' 'w87_11:int x = 1\nint y;\nint main(void) { return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x87.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "w87_1.c:2: error: expected ';' at end of declaration
w87_2.c:3: error: expected ';' after expression
w87_3.c:6: error: expected '}'
w87_4.c:4: error: extraneous closing brace ('}')
w87_5.c:1: error: expected ';' after return statement
w87_6.c:3: error: expected ';' after expression
w87_7.c:2: error: expected ';' in 'for' statement specifier
w87_8.c:2: error: expected '}'
w87_9.c:2: error: expected expression
w87_10.c:3: error: expected '(' after 'if'
w87_11.c:1: error: expected ';' after top level declarator"
check "C++: a block's missing '}', a for's specifier, an if with no '(' and a statement's end, in clang++'s words (1.6.87)" "$(for nb in 'x87_1:int main() {\n  int x = 1;\n  if (x) {\n    x = 2;\n  return x;\n}\n' 'x87_2:int main() {\n  for (int i = 0; i < 3 i++) {}\n  return 0;\n}\n' 'x87_3:int main() {\n  int x = 1;\n  if x > 0 return 1;\n  return 0;\n}\n' 'x87_4:int main() {\n  int x = 1;\n  x = 2\n  return x;\n}\n' 'x87_5:template <class T> constexpr T pi{3};\nint main() {\n  int x = pi<int>\n  return x;\n}\n' 'x87_6:enum class E { A B };\nint main() { return 0; }\n' 'x87_7:template <class T> struct Box { int v; };\nstruct P;\nint main() {\n  auto b = Box<struct P>{1 + 2};\n  int x = b.v;\n  x = x +;\n  return x;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x87.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "x87_1.cpp:6: error: expected '}'
x87_2.cpp:2: error: expected ';' in 'for' statement specifier
x87_3.cpp:3: error: expected '(' after 'if'
x87_4.cpp:3: error: expected ';' after expression
x87_5.cpp:3: error: expected ';' at end of declaration
x87_6.cpp:1: error: missing ',' between enumerators
x87_7.cpp:6: error: expected expression"
# AN EXPRESSION MISSING, A PARENTHESIS UNBALANCED, TWO VALUES AFTER return, A BIT-FIELD'S ADDRESS, AN ARRAY OF VOID, A BLOCK'S
# ARRAY OF NO SIZE, AN INTEGER FOR A POINTER AND A STRING FOR AN INTEGER, IN CLANG'S WORDS (1.6.86; dr_syn_stop/4,
# ccl_args_next//1, ck_void_fault_item/3, ck_decl_fault/3, ck_int_valued/1, ir_str_arr_text/2): each was a syntax error, `not
# lowered yet', LLVM's parser, the safe part's words or a decayed type's
check "C: an expression missing, a parenthesis unbalanced and two values after return, in clang's words, and the forms beside them that clang takes (1.6.86)" "$(for nb in 's86_1:int main(void) {\n  int x;\n  x = ;\n  return 0;\n}\n' 's86_2:int main(void) {\n  int x = 1;\n  x = x + ;\n  return x;\n}\n' 's86_3:int g(int a, int b) { return a + b; }\nint main(void) {\n  return g(1, );\n}\n' 's86_4:int main(void) {\n  int y = (1;\n  return y;\n}\n' 's86_5:int main(void) {\n  int k = 1;\n  if (k) {\n    k = (k + 2;\n  }\n  return 0;\n}\n' 's86_6:int main(void) {\n  int y = 1);\n  return y;\n}\n' 's86_7:void g(int);\nint main(void) {\n  g(1));\n  return 0;\n}\n' 's86_8:int main(void) {\n  int x = 0;\n  while (x)) x--;\n  return 0;\n}\n' 's86_9:int main(void) {\n  int x = 0;\n  if (x)) x--;\n  return 0;\n}\n' 's86_10:int main(void) {\n  return 1 2;\n}\n' 's86_11:int main(void) {\n  int k = 3;\n  return k);\n}\n' 's86_12:int main(void) {\n  int a[3] = {1, 2, };\n  int k = (a[0] + a[1]) * 2;\n  for (int i = 0; i < 3; i++) { k += a[i]; }\n  return k - 9;\n}\n' 's86_13:int main(void) {\n  int k = 0;\n  for (int i = 0; i < 3; i++) k += i;\n  k = k + ;\n  return k;\n}\n' 's86_14:int main(void) {\n  if (1) return 0;\n  int y = 1);\n  return y;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x86.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "s86_1.c:3: error: expected expression
s86_2.c:3: error: expected expression
s86_3.c:3: error: expected expression
s86_4.c:2: error: expected ')'
s86_5.c:4: error: expected ')'
s86_6.c:2: error: extraneous ')' before ';'
s86_7.c:3: error: extraneous ')' before ';'
s86_8.c:3: error: extraneous ')' after condition, expected a statement
s86_9.c:3: error: extraneous ')' after condition, expected a statement
s86_10.c:2: error: expected ';' after return statement
s86_11.c:3: error: expected ';' after return statement
s86_12.c: builds
s86_13.c:4: error: expected expression
s86_14.c:3: error: extraneous ')' before ';'"
check "C++: an expression missing and a parenthesis unbalanced, in clang++'s words, and captures and lists beside them (1.6.86)" "$(for nb in 't86_1:int main() {\n  int x;\n  x = ;\n  return 0;\n}\n' 't86_2:int g(int a, int b) { return a + b; }\nint main() {\n  return g(1, );\n}\n' 't86_3:int main() {\n  int x = 3;\n  return x);\n}\n' 't86_4:int main() {\n  int x = 1, y = 2;\n  auto f = [=]() { return x + y; };\n  auto g = [=, &y]() { y++; return x; };\n  return f() + g() - 4;\n}\n' 't86_5:struct S { int v[2]; S() : v{1, 2,} {} };\nint main() {\n  S s;\n  int a[] = {1, 2, };\n  return s.v[1] - 2 + a[1] - 2;\n}\n' 't86_6:int main() {\n  int x = 1;\n  auto f = [=]() { return x; };\n  auto g = [=, &x]() { return x; };\n  return 1 2;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x86.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "t86_1.cpp:3: error: expected expression
t86_2.cpp:3: error: expected expression
t86_3.cpp:3: error: expected ';' after return statement
t86_4.cpp: builds
t86_5.cpp: builds
t86_6.cpp:5: error: expected ';' after return statement"
check "C: a bit-field's address, an array of void and a block's array of no size, in clang's words, and the arrays that clang takes (1.6.86)" "$(for nb in 'u86_1:struct B { int f : 3; } b;\nint main(void) {\n  int *p = &b.f;\n  return p == 0;\n}\n' 'u86_2:int main(void) {\n  void a[3];\n  return 0;\n}\n' 'u86_3:void g[2];\nint main(void) { return 0; }\n' 'u86_4:typedef void V3[3];\nint main(void) { return 0; }\n' 'u86_5:int f(void p[]) { return 0; }\nint main(void) { return 0; }\n' 'u86_6:int main(void) {\n  void (*p)[3] = 0;\n  return p == 0;\n}\n' 'u86_7:typedef void V;\nint main(void) {\n  V a[2];\n  return 0;\n}\n' 'u86_8:int main(void) {\n  int z[];\n  return 0;\n}\n' 'u86_9:int main(void) {\n  static int z[];\n  return 0;\n}\n' 'u86_10:int z[];\nint main(void) { return z[0]; }\n' 'u86_11:int main(void) {\n  int z[] = {1, 2};\n  extern int w[];\n  return z[1] - 2;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x86.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "u86_1.c:3: error: address of bit-field requested
u86_2.c:2: error: array has incomplete element type 'void'
u86_3.c:1: error: array has incomplete element type 'void'
u86_4.c:1: error: array has incomplete element type 'void'
u86_5.c:1: error: array has incomplete element type 'void'
u86_6.c:2: error: array has incomplete element type 'void'
u86_7.c:3: error: array has incomplete element type 'V' (aka 'void')
u86_8.c:2: error: definition of variable with array type needs an explicit size or an initializer
u86_9.c:2: error: definition of variable with array type needs an explicit size or an initializer
u86_10.c: builds
u86_11.c: builds"
check "C: an integer or a character for a pointer and a string for an integer, in clang's words, before the safe part (1.6.86)" "$(for nb in 'v86_1:int main(void) {\n  char *s = \047a\047;\n  return s == 0;\n}\n' 'v86_2:int main(void) {\n  int *p = 5;\n  return p == 0;\n}\n' 'v86_3:int main(void) {\n  char *s = (char) 65;\n  return s == 0;\n}\n' 'v86_4:int main(void) {\n  int k = 3;\n  int *p = k;\n  return p == 0;\n}\n' 'v86_5:int main(void) {\n  int a = "str";\n  return a;\n}\n' 'v86_6:int main(void) {\n  int a;\n  a = "xy";\n  return a;\n}\n' 'v86_7:void g(int);\nint main(void) {\n  g("xyz");\n  return 0;\n}\n' 'v86_8:int main(void) {\n  char c = "ab";\n  return c;\n}\n' 'v86_10:int g(void) { return 1; }\nint main(void) {\n  int *p = g();\n  return p == 0;\n}\n' 'v86_9:#include <stdlib.h>\nint main(void) {\n  int *q = malloc(4);\n  int *p = q;\n  free(p);\n  long n = 2;\n  char *s = (char *) n;\n  return s == 0;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x86.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "v86_1.c:2: error: incompatible integer to pointer conversion initializing 'char *' with an expression of type 'int' [-Wint-conversion]
v86_2.c:2: error: incompatible integer to pointer conversion initializing 'int *' with an expression of type 'int' [-Wint-conversion]
v86_3.c:2: error: incompatible integer to pointer conversion initializing 'char *' with an expression of type 'char' [-Wint-conversion]
v86_4.c:3: error: incompatible integer to pointer conversion initializing 'int *' with an expression of type 'int'; take the address with & [-Wint-conversion]
v86_5.c:2: error: incompatible pointer to integer conversion initializing 'int' with an expression of type 'char[4]' [-Wint-conversion]
v86_6.c:3: error: incompatible pointer to integer conversion assigning to 'int' from 'char[3]' [-Wint-conversion]
v86_7.c:3: error: incompatible pointer to integer conversion passing 'char[4]' to parameter of type 'int' [-Wint-conversion]
v86_8.c:2: error: incompatible pointer to integer conversion initializing 'char' with an expression of type 'char[3]' [-Wint-conversion]
v86_10.c:3: error: incompatible integer to pointer conversion initializing 'int *' with an expression of type 'int' [-Wint-conversion]
v86_9.c: builds"
# C23'S WORDS BELOW C23, A NUMBER THAT IS NO CONSTANT, A LITERAL THAT NO OPERATOR TAKES, A MEMBER DECLARED TWICE, A FUNCTION
# DEFINED IN A BLOCK, A LOCAL DECLARED AGAIN WITH ANOTHER TYPE AND THE PREPROCESSOR'S FAULTS, IN CLANG'S WORDS (1.6.85;
# dr_c23_stop/4, ck_plain_value/3, pp_num_fault/2, cpp_udl_check/2, ccl_member_dups/4, dr_fndef_stop/3, ck_redef_kind/4,
# pp_cond_open/1 and kin): each was a syntax error, a lexical error, `not lowered yet', a number the lexer cut, or built
check "C at C17: C23's words below C23 and a value that nothing declares, in clang's words (1.6.85)" "$(for nb in 'c85a1:int main(void) {\n  unsigned char c = u8\047a\047;\n  return c;\n}\n' 'c85a2:int main(void) {\n  int x = 1;\n  typeof(x) y = x;\n  return y;\n}\n' 'c85a3:int main(void) {\n  constexpr int k = 4;\n  return k;\n}\n' 'c85a4:int main(void) {\n  auto x = 3;\n  return x;\n}\n' 'c85a5:int main(void) {\n  void *p = nullptr;\n  return p == 0;\n}\n' 'c85a6:int main(void) {\n  int x = undeclared_thing + 1;\n  return x;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -std=c17 -c $n.c -o x85.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "c85a1.c:2: error: use of undeclared identifier 'u8'
c85a2.c:3: error: call to undeclared function 'typeof'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
c85a3.c:2: error: use of undeclared identifier 'constexpr'
c85a4.c:2: error: type specifier missing, defaults to 'int'; ISO C99 and later do not support implicit int [-Wimplicit-int]
c85a5.c:2: error: use of undeclared identifier 'nullptr'
c85a6.c:2: error: use of undeclared identifier 'undeclared_thing'"
check "C: a number that is no constant, in clang's words (1.6.85)" "$(for nb in 'n85_1:int main(void) {\n  double x = 08;\n  return (int) x;\n}\n' 'n85_2:int main(void) {\n  double x = 0128;\n  return (int) x;\n}\n' 'n85_3:int main(void) {\n  double x = 0x;\n  return (int) x;\n}\n' 'n85_4:int main(void) {\n  double x = 1e;\n  return (int) x;\n}\n' 'n85_5:int main(void) {\n  double x = 1.5e-;\n  return (int) x;\n}\n' 'n85_6:int main(void) {\n  double x = 0x1p;\n  return (int) x;\n}\n' 'n85_7:int main(void) {\n  double x = 0x1.8;\n  return (int) x;\n}\n' 'n85_8:int main(void) {\n  double x = 0b;\n  return (int) x;\n}\n' 'n85_9:int main(void) {\n  double x = 0b12;\n  return (int) x;\n}\n' 'n85_10:int main(void) {\n  double x = 1.0ff;\n  return (int) x;\n}\n' 'n85_11:int main(void) {\n  double x = 12abc;\n  return (int) x;\n}\n' 'n85_12:int main(void) {\n  double x = 1uu;\n  return (int) x;\n}\n' 'n85_13:int main(void) {\n  double x = 0x1g;\n  return (int) x;\n}\n' 'n85_14:int main(void) {\n  double x = 1.2.3;\n  return (int) x;\n}\n' 'n85_15:int main(void) {\n  double x = 1lul;\n  return (int) x;\n}\n' 'n85_16:int main(void) {\n  double x = 0xe+1;\n  return (int) x;\n}\n' 'n85_17:int main(void) {\n  double x = .5e;\n  return (int) x;\n}\n' 'n85_18:int main(void) {\n  double x = 1_000;\n  return (int) x;\n}\n' 'n85_19:int main(void) {\n  double x = 0.5f2;\n  return (int) x;\n}\n' 'n85_20:int main(void) {\n  double x = 1fl;\n  return (int) x;\n}\n' 'n85_21:int main(void) {\n  double x = 0x.p1;\n  return (int) x;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x85.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "n85_1.c:2: error: invalid digit '8' in octal constant
n85_2.c:2: error: invalid digit '8' in octal constant
n85_3.c:2: error: invalid suffix 'x' on integer constant
n85_4.c:2: error: exponent has no digits
n85_5.c:2: error: exponent has no digits
n85_6.c:2: error: exponent has no digits
n85_7.c:2: error: hexadecimal floating constant requires an exponent
n85_8.c:2: error: invalid digit 'b' in octal constant
n85_9.c:2: error: invalid digit '2' in binary constant
n85_10.c:2: error: invalid suffix 'ff' on floating constant
n85_11.c:2: error: invalid digit 'a' in decimal constant
n85_12.c:2: error: invalid suffix 'uu' on integer constant
n85_13.c:2: error: invalid suffix 'g' on integer constant
n85_14.c:2: error: invalid suffix '.3' on floating constant
n85_15.c:2: error: invalid suffix 'lul' on integer constant
n85_16.c:2: error: invalid suffix '+1' on integer constant
n85_17.c:2: error: exponent has no digits
n85_18.c:2: error: invalid suffix '_000' on integer constant
n85_19.c:2: error: invalid suffix 'f2' on floating constant
n85_20.c:2: error: invalid digit 'f' in decimal constant
n85_21.c:2: error: hexadecimal floating constant requires a significand"
check "C++: a number that is no constant and a literal that no operator takes, in clang++'s words (1.6.85)" "$(for nb in 'x85_1:int main() {\n  auto x = 08;\n  return 0;\n}\n' 'x85_2:int main() {\n  auto x = 0x1.8;\n  return 0;\n}\n' 'x85_3:int main() {\n  auto x = 1e;\n  return 0;\n}\n' 'x85_4:int main() {\n  auto x = 12abc;\n  return 0;\n}\n' 'x85_5:int main() {\n  auto x = 1_km;\n  return 0;\n}\n' 'x85_6:int main() {\n  auto x = 1.5_km;\n  return 0;\n}\n' 'x85_7:int main() {\n  auto x = "ab"_km;\n  return 0;\n}\n' 'x85_8:int main() {\n  auto x = \047c\047_km;\n  return 0;\n}\n' 'x85_9:unsigned long long operator""_km(unsigned long long v) { return v; }\nint main() {\n  auto x = 1.5_km;\n  return 0;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x85.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "x85_1.cpp:2: error: invalid digit '8' in octal constant
x85_2.cpp:2: error: hexadecimal floating literal requires an exponent
x85_3.cpp:2: error: exponent has no digits
x85_4.cpp:2: error: invalid digit 'a' in decimal constant
x85_5.cpp:2: error: no matching literal operator for call to 'operator\"\"_km' with argument of type 'unsigned long long' or 'const char *', and no matching literal operator template
x85_6.cpp:2: error: no matching literal operator for call to 'operator\"\"_km' with argument of type 'long double' or 'const char *', and no matching literal operator template
x85_7.cpp:2: error: no matching literal operator for call to 'operator\"\"_km' with arguments of types 'const char *' and '__size_t' (aka 'unsigned long'), and no matching literal operator template
x85_8.cpp:2: error: no matching literal operator for call to 'operator\"\"_km' with argument of type 'char'
x85_9.cpp:3: error: no matching literal operator for call to 'operator\"\"_km' with argument of type 'long double' or 'const char *', and no matching literal operator template"
check "C: a member declared twice, a function defined in a block and a local declared again with another type, in clang's words (1.6.85)" "$(for nb in 'd85_1:struct S {\n  int a;\n  double b, a;\n};\nint main(void) { return 0; }\n' 'd85_2:union U {\n  int a;\n  char a;\n};\nint main(void) { return 0; }\n' 'd85_3:struct S {\n  int a : 3;\n  int a : 2;\n};\nint main(void) { return 0; }\n' 'd85_4:void f(void) {\n  int g(void) {\n    return 1;\n  }\n}\nint main(void) { return 0; }\n' 'd85_5:int main(void) {\n  char q = 0;\n  int q = 3;\n  return q;\n}\n' 'd85_6:int main(void) {\n  int a[2];\n  int a[3];\n  return 0;\n}\n' 'd85_7:void f(int a) {\n  char a = 1;\n}\nint main(void) { return 0; }\n' 'd85_8:int main(void) {\n  int q = 0;\n  int q = 3;\n  return q;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x85.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "d85_1.c:3: error: duplicate member 'a'
d85_2.c:3: error: duplicate member 'a'
d85_3.c:3: error: duplicate member 'a'
d85_4.c:2: error: function definition is not allowed here
d85_5.c:3: error: redefinition of 'q' with a different type: 'int' vs 'char'
d85_6.c:3: error: redefinition of 'a' with a different type: 'int[3]' vs 'int[2]'
d85_7.c:2: error: redefinition of 'a' with a different type: 'char' vs 'int'
d85_8.c:3: error: redefinition of 'q'"
check "C++: a member declared twice, a function defined in a block and a local declared again with another type, in clang++'s words (1.6.85)" "$(for nb in 'e85_1:struct S {\n  int x;\n  int x;\n};\nint main() { return 0; }\n' 'e85_2:int main() {\n  int h(int x) { return x; }\n  return 0;\n}\n' 'e85_3:int main() {\n  char q = 0;\n  int q = 3;\n  return q;\n}\n' 'e85_4:int main() {\n  struct L { int g() { return 1; } } l;\n  return l.g() - 1;\n}\n' 'e85_5:int main() {\n  struct L { int g() { return 2; } };\n  int f(void) { return 1; }\n  return 0;\n}\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.cpp; o=$("$ROOT/bin/cicilang++" -c $n.cpp -o x85.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.cpp: builds}"; done)" "e85_1.cpp:3: error: duplicate member 'x'
e85_2.cpp:2: error: function definition is not allowed here
e85_3.cpp:3: error: redefinition of 'q' with a different type: 'int' vs 'char'
e85_4.cpp: builds
e85_5.cpp:3: error: function definition is not allowed here"
check "C: the preprocessor's faults of a comment and of the directives, in clang's words, and the conditionals that clang takes (1.6.85)" "$(for nb in 'p85_1:int x = 1; /* open\nint main(void) { return 0; }\n' 'p85_2:int x = 1;\n#\n#foo\nint main(void) { return 0; }\n' 'p85_3:int x = 1;\n#if\n#endif\nint main(void) { return 0; }\n' 'p85_4:int x = 1;\n#endif\nint main(void) { return 0; }\n' 'p85_5:int x = 1;\n#if 1\nint main(void) { return 0; }\n' 'p85_6:int x = 1;\n#else\n#endif\nint main(void) { return 0; }\n' 'p85_7:int x = 1;\n#elif 1\n#endif\nint main(void) { return 0; }\n' 'p85_8:#define\nint main(void) { return 0; }\n' 'p85_9:#define 3x 4\nint main(void) { return 0; }\n' 'p85_10:#undef\nint main(void) { return 0; }\n' 'p85_11:#line abc\nint main(void) { return 0; }\n' 'p85_12:#ifdef\n#endif\nint main(void) { return 0; }\n' 'p85_13:int main(void) { return 0; }\n#if 1\n#if 0\n#endif\n' 'p85_14:#define A 2\n#if A == 1\nint x = 1;\n#elif A == 2\n# if defined(B)\nint x = 9;\n# else\nint x = 2;\n# endif\n#else\nint x = 3;\n#endif\n#if 0\n#foo bar\n#endif\nint main(void) { return x - 2; }\n' 'p85_15:int main(void) { return 0; }\n#if 0\nint y;\n' 'p85_16:#define A\n#ifdef A\nint x;\n#else\nint y;\n#endif\n#ifndef B\nint z;\n#elif 1\nint w;\n#endif\nint main(void) { return 0; }\n'; do n=${nb%%:*}; printf "${nb#*:}" > $n.c; o=$("$CICILI" -c $n.c -o x85.o < /dev/null 2>&1 | grep -m1 "error:"); echo "${o:-$n.c: builds}"; done)" "p85_1.c:1: error: unterminated /* comment
p85_2.c:3: error: invalid preprocessing directive
p85_3.c:2: error: expected value in expression
p85_4.c:2: error: #endif without #if
p85_5.c:2: error: unterminated conditional directive
p85_6.c:2: error: #else without #if
p85_7.c:2: error: #elif without #if
p85_8.c:1: error: macro name missing
p85_9.c:1: error: macro name must be an identifier
p85_10.c:1: error: macro name missing
p85_11.c:1: error: #line directive requires a positive integer argument
p85_12.c:1: error: macro name missing
p85_13.c:2: error: unterminated conditional directive
p85_14.c: builds
p85_15.c:2: error: unterminated conditional directive
p85_16.c: builds"
# C++'S -fsyntax-only RUNS THE DESUGARING, THE CHECK AND THE LOWERING, WITH NO CODE GENERATION, AS C'S (1.6.82; dr_c/5), and GCC'S
# `#pragma GCC error' IS AN #error (pp_directive_/8): a call of what is no function and a pointer for a builtin's integer parameter
# were refused by `-c' alone, and the pragma was dropped
check "C++'s -fsyntax-only refuses what -c refuses, in clang++'s words, GCC's error pragma is clang's #error, and -E spells #pragma pack back (1.6.82)" "$(for f in callobj_local builtin_param; do "$ROOT/bin/cicilang++" -fsyntax-only "$ROOT/test/cpp/$f.cpp" 2>&1 | grep -m1 error | sed "s|$ROOT/test/cpp/||"; done; printf '#pragma GCC error "stop here"\nint main(void) { return 0; }\n' > gccerr82.c; "$CICILI" -fsyntax-only gccerr82.c 2>&1 | grep -m1 error; printf '#pragma pack(push, 1)\nstruct s { char c; int i; };\n#pragma pack(pop)\n_Pragma("pack(2)")\n' > pk82.c; "$CICILI" -E pk82.c | grep pragma)" "callobj_local.cpp:1: error: called object type 'int' is not a function or function pointer
builtin_param.cpp:3: error: cannot initialize a parameter of type 'unsigned int' with an lvalue of type 'char *'
gccerr82.c:1: error: stop here
#pragma pack(push, 1)
#pragma pack(pop)
#pragma pack(2)"
# AN INCLUDE'S QUESTION IN A TEXT LINE, A POISONED NAME'S USE AND AN UNDECLARED CALL'S FLAG, IN CLANG'S WORDS (1.6.84;
# ccl_primary_//3, pp_toks/6's poison, ccl_implicit_tail/1): the first was a syntax error, the second was built, the third
# lacked `[-Wimplicit-function-declaration]'
check "C and C++: __has_include in a text line, a poisoned name's use and an undeclared call, in clang's words, and -E spells #pragma weak back (1.6.84)" "$(printf '#include <stdio.h>\nint main(void) { return __has_include(<stdio.h>); }\n' > hi84.c; printf 'int main() { return __has_include_next(<cstdio>); }\n' > hi84.cpp; printf '#pragma GCC poison bad_name other\nint main(void) {\n  int other = 1;\n  return other;\n}\n' > po84.c; printf 'int main(void) { return later_fn(2); }\n' > un84.c; for f in hi84.c po84.c un84.c; do "$CICILI" -c $f -o x84.o 2>&1 | head -1; done; "$ROOT/bin/cicilang++" -c hi84.cpp -o x84.o 2>&1 | head -1; printf '#pragma weak wf84\nint wf84(void);\n' > pw84.c; "$CICILI" -E pw84.c 2>&1 | grep pragma)" "hi84.c:2: error: '__has_include' must be used within a preprocessing directive
po84.c:3: error: attempt to use a poisoned identifier
un84.c:1: error: call to undeclared function 'later_fn'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
hi84.cpp:1: error: '__has_include_next' must be used within a preprocessing directive
#pragma weak wf84"
# CLANG'S BUILTINS CALLED WITH ANOTHER COUNT OR MISFIT OPERANDS, IN CLANG'S WORDS (1.6.81; ccl_builtin_count/4, the lowering's
# ir_call/4): each was `call to undeclared function', taken with a word too many, or `not lowered yet'; and a pointer given its
# own alignment, `p = __builtin_align_up(p, 8)', is taken (ck_plain_value/3)
check "C: clang's builtins called with another count or misfit operands, in clang's words (1.6.81)" "$(n=0; for st in 'x = __builtin_rotateleft32(x)' 'x = __builtin_bitreverse32(x, x)' 'i = __builtin_clzg(x, 1, 2)' '__builtin_prefetch(p, 0, 1, 2)' '__builtin_prefetch()' 'i = __builtin_fpclassify(0, 1, 2, 3, d)' 'i = __builtin_sadd_overflow(1, 2)' 'x = __builtin_addc(x, x, x)' 'i = __builtin_constant_p()' 'i = __builtin_popcount(x, x)' 'i = __builtin_isnan(i)' 'i = __builtin_isinf(s)' 'i = __builtin_isgreater(i, i)' 'i = __builtin_isgreater(p, d)' 'i = __builtin_add_overflow(d, 1, &i)' 'i = __builtin_add_overflow(1, 2, 3)' 'i = __builtin_mul_overflow(1, 2, (const int *)&i)' 'i = __builtin_isfpclass(d, i)' 'i = __builtin_isfpclass(d, 1024)' 'p = __builtin_align_up(p, 3)' 'p = __builtin_align_up(p, 0)' 'i = __builtin_is_aligned(d, 4)' 'i = __builtin_elementwise_abs(x)' 'i = __builtin_elementwise_sqrt(i)' 'i = __builtin_elementwise_popcount(d)' 'i = __builtin_elementwise_max(p, p) != 0' 'i = __builtin_elementwise_max(i, d)' 'i = __builtin_elementwise_fma(d, d, i)' 'x = __builtin_bswap32(p)' 'i = __builtin_sadd_overflow(p, 1, &i)' 'i = __builtin_elementwise_min(i, x)' 'p = __builtin_assume_aligned(p)' 'i = (int)__builtin_object_size(p)' 'i = __builtin_ffs(i, i)' 'x = __builtin_bswap32(s)' 'i = __builtin_ffs(s)'; do n=$((n + 1)); printf '#include <stdio.h>\nstruct S { int a; };\nint main(void) {\n  unsigned x = 5; double d = 1.0; int i = 3; char *p = 0; struct S s = {1}; (void)p; (void)d; (void)i; (void)s;\n  %s;\n  return 0;\n}\n' "$st" > bi81_$n.c; "$CICILI" -std=c17 -fsyntax-only bi81_$n.c 2>&1 | grep -m1 error; done; printf 'int main(void) {\n  char *p = 0;\n  p = __builtin_align_up(p, 8);\n  p = __builtin_assume_aligned(p, 8);\n  return p != 0;\n}\n' > bi81ok.c; "$CICILI" -std=c17 -fsyntax-only bi81ok.c > /dev/null 2>&1; echo "bi81ok: $?")" "bi81_1.c:5: error: too few arguments to function call, expected 2, have 1
bi81_2.c:5: error: too many arguments to function call, expected 1, have 2
bi81_3.c:5: error: too many arguments to function call, expected at most 2, have 3
bi81_4.c:5: error: too many arguments to function call, expected at most 3, have 4
bi81_5.c:5: error: too few arguments to function call, expected at least 1, have 0
bi81_6.c:5: error: too few arguments to function call, expected 6, have 5
bi81_7.c:5: error: too few arguments to function call, expected 3, have 2
bi81_8.c:5: error: too few arguments to function call, expected 4, have 3
bi81_9.c:5: error: too few arguments to function call, expected 1, have 0
bi81_10.c:5: error: too many arguments to function call, expected 1, have 2
bi81_11.c:5: error: floating point classification requires argument of floating point type (passed in 'int')
bi81_12.c:5: error: floating point classification requires argument of floating point type (passed in 'struct S')
bi81_13.c:5: error: ordered compare requires two args of floating point type ('int' and 'int')
bi81_14.c:5: error: ordered compare requires two args of floating point type ('char *' and 'double')
bi81_15.c:5: error: operand argument to overflow builtin must be an integer type ('double' invalid)
bi81_16.c:5: error: result argument to overflow builtin must be a pointer to a non-const integer type ('int' invalid)
bi81_17.c:5: error: result argument to overflow builtin must be a pointer to a non-const integer type ('const int *' invalid)
bi81_18.c:5: error: argument to '__builtin_isfpclass' must be a constant integer
bi81_19.c:5: error: argument value 1024 is outside the valid range [0, 1023]
bi81_20.c:5: error: requested alignment is not a power of 2
bi81_21.c:5: error: requested alignment must be 1 or greater
bi81_22.c:5: error: operand of type 'double' where arithmetic or pointer type is required
bi81_23.c:5: error: 1st argument must be a scalar or vector of signed integer or floating-point types (was 'unsigned int')
bi81_24.c:5: error: 1st argument must be a scalar or vector of floating-point types (was 'int')
bi81_25.c:5: error: 1st argument must be a scalar or vector of integer types (was 'double')
bi81_26.c:5: error: 1st argument must be a vector, integer or floating-point type (was 'char *')
bi81_27.c:5: error: arguments are of different types ('int' vs 'double')
bi81_28.c:5: error: 3rd argument must be a scalar or vector of floating-point types (was 'int')
bi81_29.c:5: error: incompatible pointer to integer conversion passing 'char *' to parameter of type 'unsigned int' [-Wint-conversion]
bi81_30.c:5: error: incompatible pointer to integer conversion passing 'char *' to parameter of type 'int' [-Wint-conversion]
bi81_31.c:5: error: arguments are of different types ('int' vs 'unsigned int')
bi81_32.c:5: error: too few arguments to function call, expected 2, have 1
bi81_33.c:5: error: too few arguments to function call, expected 2, have 1
bi81_34.c:5: error: too many arguments to function call, expected 1, have 2
bi81_35.c:5: error: passing 'struct S' to parameter of incompatible type 'unsigned int'
bi81_36.c:5: error: passing 'struct S' to parameter of incompatible type 'int'
bi81ok: 0"
# GCC'S CHOICE OF AN EXPRESSION BY A NON-CONSTANT, IN CLANG'S WORDS, AND AN INTEGER PLUS A POINTER, A BORROW (1.6.80)
check "C: GCC's choice of an expression by a non-constant, and an integer plus a pointer, a borrow (1.6.80)" "$(n=0; for body in 'int main(void) {\n  int k = 1;\n  return __builtin_choose_expr(k, 1, 2);\n}' '#include <stdlib.h>\nint main(void) {\n  char *m = malloc(8);\n  char *q = 2 + m;\n  free(m);\n  return *q;\n}'; do n=$((n + 1)); printf '%b\n' "$body" > gnu80_$n.c; "$CICILI" -std=c17 -fsyntax-only gnu80_$n.c 2>&1 | grep -m1 error; done)" "gnu80_1.c:3: error: '__builtin_choose_expr' requires a constant expression
gnu80_2.c:6: error: use of a borrow after its owner was consumed: 'q' in borrowed_from(m) (function main)"

# GNU'S CASE RANGES AND LABELS AS VALUES, AND A JUMP INTO A CLEANUP'S OR A VARIABLE-LENGTH ARRAY'S SCOPE, IN CLANG'S WORDS (1.6.79):
# a range's overlaps and its bound of no integer type, a label that the function does not declare, a computed goto's operand,
# its jump out of a cleanup's scope and into an array's, a goto into an array's scope and over a cleanup, and no label's address
check "C: GNU's case ranges and labels as values, and jumps into a cleanup's or an array's scope, in clang's words (1.6.79)" "$(n=0; for body in 'int f(int x) {\n  switch (x) {\n  case 1 ... 3: return 1;\n  case 2: return 2;\n  }\n  return 0;\n}' 'int f(int x) {\n  switch (x) {\n  case 1 ... 3: return 1;\n  case 3 ... 9: return 2;\n  }\n  return 0;\n}' 'int f(int x) {\n  switch (x) {\n  case 4: return 2;\n  case 1 ... 9: return 1;\n  }\n  return 0;\n}' 'int f(double d) {\n  switch (1) {\n  case 1 ... d: return 1;\n  }\n  return 0;\n}' 'enum { A = 1, B = 5 };\nint f(int x) {\n  switch (x) {\n  case A ... B: return 1;\n  case 3: return 2;\n  }\n  return 0;\n}' 'int main(void) {\n  void *p = &&nowhere;\n  return p != 0;\n}' 'int main(void) {\n  int i = 0;\n  goto *i;\nL: return 0;\n}' 'void done(int *p) { (void)p; }\nint main(void) {\n  void *t = &&out;\n  {\n    int v __attribute__((cleanup(done))) = 1;\n    goto *t;\n  }\nout:\n  return 0;\n}' 'int main(void) {\n  int n = 3;\n  void *t = &&in;\n  goto *t;\n  {\n    int a[n];\n  in:\n    a[0] = 1;\n    return a[0];\n  }\n}' 'int main(void) {\n  int n = 3;\n  goto in;\n  {\n    int a[n];\n  in:\n    a[0] = 1;\n    return a[0];\n  }\n}' 'int main(void) {\n  double d = 0;\n  goto *d;\nL: return 0;\n}' 'int main(void) {\n  long i = 0;\n  goto *i;\n}' 'void done(int *p) { (void)p; }\nint main(void) {\n  goto out;\n  int v __attribute__((cleanup(done))) = 1;\nout:\n  return 0;\n}' 'int main(void) {\n  struct S { int v; } s = {0};\n  goto *s;\n}' 'int main(void) {\n  int a[2];\n  goto *a;\n}'; do n=$((n + 1)); printf '%b\n' "$body" > gnu79_$n.c; "$CICILI" -std=c17 -fsyntax-only gnu79_$n.c 2>&1 | grep -m1 error; done)" "gnu79_1.c:3: error: duplicate case value '2'
gnu79_2.c:4: error: duplicate case value '3'
gnu79_3.c:4: error: duplicate case value '4'
gnu79_4.c:3: error: integer constant expression must have integer type, not 'double'
gnu79_5.c:4: error: duplicate case value '3'
gnu79_6.c:2: error: use of undeclared label 'nowhere'
gnu79_7.c:3: error: incompatible integer to pointer conversion passing 'int' to parameter of type 'const void *' [-Wint-conversion]
gnu79_8.c:6: error: cannot jump from this indirect goto statement to one of its possible targets
gnu79_9.c:4: error: cannot jump from this indirect goto statement to one of its possible targets
gnu79_10.c:3: error: cannot jump from this goto statement to its label
gnu79_11.c:3: error: passing 'double' to parameter of incompatible type 'const void *'
gnu79_12.c:3: error: incompatible integer to pointer conversion passing 'long' to parameter of type 'const void *' [-Wint-conversion]
gnu79_13.c:3: error: cannot jump from this goto statement to its label
gnu79_14.c:3: error: passing 'struct S' to parameter of incompatible type 'const void *'
gnu79_15.c:3: error: indirect goto in function with no address-of-label expressions"

check "--version names cicilang, its version's three numbers (1.1.0), cocolog's and LLVM's" "$("$CICILI" --version | sed 's/^cicilang [0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]* (cocolog [0-9][0-9.]*; LLVM [0-9.]*)$/shape ok/')" "shape ok"
s0=$(date +%s); first=$("$CICILI" "$R/run/hello.c" -o hello && ./hello); t_first=$(( $(date +%s) - s0 ))
check "cicilang hello.c -o hello: a binary that runs" "$first" "hello, cicilang"
check "and with no -o, a.out, as clang" "$("$CICILI" "$R/run/forty2.c"; ./a.out; echo "exit $?")" "exit 42"
check "-c makes NAME.o in the working directory" "$("$CICILI" -c "$R/run/forty2.c" && ls forty2.o)" "forty2.o"
case $(uname -s) in Darwin) MAIN='^_main:'; SO=dylib; SOTEXT='dynamically linked shared library' ;; *) MAIN='^main:'; SO=so; SOTEXT='shared object' ;; esac   # Mach-O prefixes a C name with `_'; ELF does not
check "-S makes NAME.s with main in it" "$("$CICILI" -S "$R/run/forty2.c" && grep -c "$MAIN" forty2.s)" "1"
check "-emit-llvm -c makes NAME.ll with the IR" "$("$CICILI" -emit-llvm -c "$R/run/forty2.c" && grep -c 'define i32 @main' forty2.ll)" "1"
check "an own array's drain is a generated function in the IR" "$("$CICILI" -emit-llvm -c "$R/run/btree.c" && grep -c 'define internal void @ccl_drain_node' btree.ll)" "1"
check "-fsyntax-only refuses a program the safe part refuses, exit 1, one line" "$("$CICILI" -fsyntax-only "$R/safe/use_after_free.c" 2>&1 | grep -c 'error: use after move of')-$("$CICILI" -fsyntax-only "$R/safe/use_after_free.c" >/dev/null 2>&1; echo $?)" "1-1"
check "the diagnostic is file:line: error: what, clang's shape" "$("$CICILI" -fsyntax-only "$R/safe/leak.c" 2>&1 | head -1 | sed "s|$R/||")" "safe/leak.c:2: error: owner leaked: 'p' in return(int(0)) (function main)"
check "two .c files and -O2 link into one program" "$("$CICILI" -O2 "$R/link/main.c" "$R/link/lib.c" -o app && ./app)" "42"
check "a .o from -c links with a .c" "$("$CICILI" -c "$R/link/lib.c" -o lib.o && "$CICILI" "$R/link/main.c" lib.o -o app2 && ./app2)" "42"
# the ABI: structs by value of every class cross between clang-built code and ours, both ways,
# and the program prints what the same program built by clang alone prints
check "variadic calls of every kind cross the ABI both ways, as clang has it" "$(clang -c "$R/link/va_main.c" -o va_main.o && clang -c "$R/link/va_func.c" -o va_func.o && "$CICILI" "$R/link/va_func.c" va_main.o -o va1 && ./va1 > va1.out && "$CICILI" "$R/link/va_main.c" va_func.o -o va2 && ./va2 > va2.out && clang "$R/link/va_main.c" "$R/link/va_func.c" -o va_ref && ./va_ref > va_ref.out && cmp -s va1.out va_ref.out && cmp -s va2.out va_ref.out && echo same && wc -l < va1.out | tr -d ' ')" "same
12"   # va_arg of a long double, an HFA, a big struct, an __int128 (0.131: an x87 long double came wrong out of LLVM's own va_arg)
# va_arg of aggregates on Apple's arm64 (0.160): no Apple machine is here, so both walks are compiled for arm64-apple-macos,
# retargeted to this host and run over one buffer laid out as Apple's ABI lays the variadic arguments out (va_darwin_main.c)
check "va_arg of aggregates on Apple's arm64 reads what clang's reads" "$(clang --target=arm64-apple-macos -O1 -S -emit-llvm -DWALK=walk_clang "$R/link/va_darwin.c" -o vdc.ll && "$CICILI" --target=arm64-apple-macos -O1 -S -emit-llvm -DWALK=walk_cicilang "$R/link/va_darwin.c" -o vdk.ll && for f in vdc vdk; do grep -v '^target \(datalayout\|triple\)' $f.ll | sed 's/"target-cpu"="[^"]*"//; s/"target-features"="[^"]*"//' > ${f}_h.ll && clang -c -w ${f}_h.ll -o $f.o || exit 1; done && clang -w "$R/link/va_darwin_main.c" vdc.o vdk.o -o vd && ./vd)" "same"
# the calling conventions and the layouts of three machines (0.244): every function's result and parameters -- the types and the
# attributes a call reads -- and a table of sizes, offsets and alignments, in cicilang's IR and in clang's (test/abisig.awk)
check "the calling conventions and layouts of x86-64, Linux's aarch64 and Apple's arm64 are clang's" "$(for t in x86_64-linux-gnu aarch64-linux-gnu arm64-apple-macos; do "$CICILI" --target=$t -std=c23 -S -emit-llvm "$R/link/abi_targets.c" -o at_ours.ll > at.log 2>&1 && clang --target=$t -std=c23 -S -emit-llvm -w "$R/link/abi_targets.c" -o at_clang.ll && for w in ours clang; do awk -f "$ROOT/test/abisig.awk" at_$w.ll | sort -u > at_$w.sig; grep '^@sizes' at_$w.ll | sed 's/^@sizes = [a-z_ ]*global //; s/, align [0-9]*$//' >> at_$w.sig; done && cmp -s at_ours.sig at_clang.sig && echo "$t $(wc -l < at_ours.sig | tr -d ' ')"; done | tr '\n' ' ')" "x86_64-linux-gnu 73 aarch64-linux-gnu 71 arm64-apple-macos 71 "
check "structs by value cross the ABI both ways, as clang has it" "$(clang -c "$R/link/abi_helper.c" -o abi_helper.o && "$CICILI" "$R/link/abi_main.c" abi_helper.o -o abi && ./abi > abi.out && clang "$R/link/abi_main.c" "$R/link/abi_helper.c" -o abi_ref && ./abi_ref > abi_ref.out && cmp -s abi.out abi_ref.out && echo same && wc -l < abi.out | tr -d ' ')" "same
7"
# A _BitInt CROSSES A CALL AS clang PASSES IT ON x86-64 (1.6.57; ir_bitint_abi/2): cicilang's main over clang's helper and
# clang's main over cicilang's helper print what clang's own build of the two prints -- one eightbyte of 33 to 63 bits, two of
# 65 to 128, memory where one register is left after five longs, and past 128 bits (x86-64 alone), results and a callback
# among them. Over 1.6.56 the first crashed and the second gave a wrong h100
check "_BitInt values cross the calls both ways, as clang passes them" "$(clang -std=c23 -c "$R/link/bitint_helper.c" -o bitint_helper.o && "$CICILI" -std=c23 "$R/link/bitint_main.c" bitint_helper.o -o bitint && ./bitint > bitint.out && "$CICILI" -std=c23 -c "$R/link/bitint_helper.c" -o bitint_ours.o && clang -std=c23 "$R/link/bitint_main.c" bitint_ours.o -o bitint2 && ./bitint2 > bitint2.out && clang -std=c23 "$R/link/bitint_main.c" "$R/link/bitint_helper.c" -o bitint_ref && ./bitint_ref > bitint_ref.out && cmp -s bitint.out bitint_ref.out && cmp -s bitint2.out bitint_ref.out && echo same)" "same"
check "GCC's alias of what the unit does not define is refused at its line in clang's words, in C and in C++, as clang -c refuses it (1.6.58)" "$(for f in "$R/alias_missing.c" "$R/alias_declonly.c" "$ROOT/test/cpp/alias_missing.cpp"; do case "$f" in *.cpp) cc="$ROOT/bin/cicilang++" ;; *) cc="$CICILI" ;; esac; "$cc" -c "$f" -o al.o 2>&1 | head -1 | sed "s|^$ROOT/test/||"; done)" "c/alias_missing.c:2: error: alias must point to a defined variable or function
c/alias_declonly.c:3: error: alias must point to a defined variable or function
cpp/alias_missing.cpp:2: error: alias must point to a defined variable or function"
# -fsyntax-only ASKS NEITHER (1.6.59; ir_codegen_off/0): an alias's target and a call of what GCC's error attribute marks are
# code generation's, and clang -fsyntax-only takes each of the four; -c refuses the calls in clang's words. Over 1.6.58 the
# syntax-only run refused each
check "... and -fsyntax-only asks neither an alias's target nor GCC's error attribute's call, as clang -fsyntax-only takes them, where -c refuses the call (1.6.59)" "$(for f in "$ROOT/test/c/alias_missing.c" "$ROOT/test/c/alias_declonly.c" "$ROOT/test/cpp/alias_missing.cpp" "$ROOT/test/c/errattr_call.c" "$ROOT/test/cpp/errattr_call.cpp"; do case "$f" in *.cpp) cc="$ROOT/bin/cicilang++" ;; *) cc="$CICILI" ;; esac; o=$("$cc" -fsyntax-only "$f" 2>&1); rc=$?; echo "${f##*/} $rc${o:+ $o}"; done; for f in "$ROOT/test/c/errattr_call.c" "$ROOT/test/cpp/errattr_call.cpp"; do case "$f" in *.cpp) cc="$ROOT/bin/cicilang++" ;; *) cc="$CICILI" ;; esac; "$cc" -c "$f" -o ea.o 2>&1 | head -1 | sed "s|^$ROOT/test/||"; done)" "alias_missing.c 0
alias_declonly.c 0
alias_missing.cpp 0
errattr_call.c 0
errattr_call.cpp 0
c/errattr_call.c:2: error: call to 'bad' declared with 'error' attribute: no
cpp/errattr_call.cpp:2: error: call to 'bad()' declared with 'error' attribute: no"
# AN OBJECT OF AN INCOMPLETE STRUCT IS CLANG'S WORDS AT ITS LINE (1.6.61; ir_incomplete_type/2, ir_incomplete_vars/3,
# ir_incomplete_sig/2, ir_sizeof_refuse/1): a local and a parameter `variable has incomplete type', a global and a static one
# `tentative definition ... never completed', a result `incomplete result type', sizeof's `invalid application', each `not
# lowered yet' over 1.6.60, three at no line, and an extern one taken; and a block's prototype of no parameter's name, before a
# definition and after one, has clang's count words, as Not done's record had it not
cf_list="incomplete_var incomplete_param incomplete_ret incomplete_sizeof incomplete_global incomplete_static incomplete_extern blkproto_many blkproto_few blkproto_later"
check "C: an object, a parameter, a result and sizeof of an incomplete struct in clang's words at the line, an extern one taken, and a block's prototype's count words (1.6.61)" "$(for f in $cf_list; do echo "$f: $("$CICILI" -c "$R/$f.c" -o inc.o 2>&1 | grep -m1 'error' | sed "s|^$R/||")"; done)" "$(for f in $cf_list; do echo "$f: $(clang -c "$R/$f.c" -o inc.o 2>&1 | grep -m1 'error:' | sed "s|^$R/||; s/^\([^:]*:[0-9]*\):[0-9]*: error/\1: error/")"; done)"
# A TYPEDEF'S NAME IS IN THE WORDS OF AN INCOMPLETE TYPE, AS CLANG SPELLS IT (1.6.67; ir_void_typedef_words/2, ir_incomplete_type/2):
# a variable of a file's and of a block's typedef of void, `variable has incomplete type 'V' (aka 'void')', where it was
# `'void'', and a variable and sizeof of a typedef of a struct declared only, `'SS' (aka 'struct S')', each `not lowered yet'
cf_list="tdaka_void tdaka_blkvoid tdaka_incomplete tdaka_sizeof"
check "C: a typedef's name with its (aka ...) in the words of void and of an incomplete struct (1.6.67)" "$(for f in $cf_list; do echo "$f: $("$CICILI" -c "$R/$f.c" -o inc.o 2>&1 | grep -m1 'error' | sed "s|^$R/||")"; done)" "$(for f in $cf_list; do echo "$f: $(clang -c "$R/$f.c" -o inc.o 2>&1 | grep -m1 'error:' | sed "s|^$R/||; s/^\([^:]*:[0-9]*\):[0-9]*: error/\1: error/")"; done)"
# A FORMAT MACRO'S ARGUMENT THAT NAMES WHAT NOTHING DECLARES YET, IN C (1.6.72; ccl_fmt_unknown/1): a later function's call,
# a later global, a library function that no header declares and a name that nothing declares, in clang's words of the
# lowering at the line -- at C23 a call is `use of undeclared identifier' --, where the macro said `cannot_format(...)'
cf_list="fmtuse_later fmtuse_val fmtuse_lib fmtuse_none"
check "C: a format macro's argument that nothing declares yet, in clang's words (1.6.72)" "$(for f in $cf_list; do echo "$f: $("$CICILI" -std=c17 -c "$R/$f.c" -o fmt.o 2>&1 | grep -m1 'error' | sed "s|^$R/||")"; done; echo "fmtuse_later23: $("$CICILI" -std=c23 -c "$R/fmtuse_later23.c" -o fmt.o 2>&1 | grep -m1 'error' | sed "s|^$R/||")")" "fmtuse_later: fmtuse_later.c:1: error: call to undeclared function 'later'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
fmtuse_val: fmtuse_val.c:1: error: use of undeclared identifier 'gv'
fmtuse_lib: fmtuse_lib.c:1: error: call to undeclared library function 'strlen' with type '__size_t (const char *)' (aka 'unsigned long (const char *)'); ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
fmtuse_none: fmtuse_none.c:1: error: call to undeclared function 'nowhere'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
fmtuse_later23: fmtuse_later23.c:1: error: use of undeclared identifier 'later'"
# THE LIBRARY FUNCTIONS PAST THE TABLE'S 143 (1.6.73; dr_lib_fn/3): <math.h>'s float and long double forms, <complex.h>'s,
# strncat, <wchar.h>'s wmem* and vfork had a call's words; and at C23 a library function's words are clang 23's, where they were
# C23's use of an undeclared identifier
check "C: the library functions past the table's 143, in clang's words, at C17 and at C23 (1.6.73)" "$(n=0; for src in 'int main(void) { return (int)acosf(1.0f); }' 'int main(void) { return (int)cbrtl(8.0L); }' 'int main(void) { return (int)nextafterf(1.0f, 2.0f); }' 'int main(void) { return (int)llroundl(2.5L); }' 'int main(void) { return (int)fmaxf(1.0f, 2.0f); }' 'int main(void) { return (int)cabs(1.0); }' 'int main(void) { return (int)__real__ csqrtf(4.0f); }' 'int main(void) { return strncat((char[8]){0}, "ab", 1) != 0; }' 'int main(void) { return wmemcpy(0, 0, 0) != 0; }' 'int main(void) { return vfork(); }'; do n=$((n + 1)); printf "$src\n" > libfn73_$n.c; "$CICILI" -std=c17 -fsyntax-only libfn73_$n.c 2>&1 | grep -m1 error; done; n=0; for src in 'int main(void) { return (int)acosf(1.0f); }' 'int main(void) { return (int)cabs(1.0); }' 'int main(void) { return (int)strlen("ab"); }' 'int main(void) { return printf("x"); }'; do n=$((n + 1)); printf "$src\n" > libfn73c23_$n.c; "$CICILI" -std=c23 -fsyntax-only libfn73c23_$n.c 2>&1 | grep -m1 error; done)" "libfn73_1.c:1: error: call to undeclared library function 'acosf' with type 'float (float)'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
libfn73_2.c:1: error: call to undeclared library function 'cbrtl' with type 'long double (long double)'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
libfn73_3.c:1: error: call to undeclared library function 'nextafterf' with type 'float (float, float)'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
libfn73_4.c:1: error: call to undeclared library function 'llroundl' with type 'long long (long double)'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
libfn73_5.c:1: error: call to undeclared library function 'fmaxf' with type 'float (float, float)'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
libfn73_6.c:1: error: call to undeclared library function 'cabs' with type 'double (_Complex double)'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
libfn73_7.c:1: error: call to undeclared library function 'csqrtf' with type '_Complex float (_Complex float)'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
libfn73_8.c:1: error: call to undeclared library function 'strncat' with type 'char *(char *, const char *, __size_t)' (aka 'char *(char *, const char *, unsigned long)'); ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
libfn73_9.c:1: error: call to undeclared library function 'wmemcpy' with type 'int *(int *, const int *, __size_t)' (aka 'int *(int *, const int *, unsigned long)'); ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
libfn73_10.c:1: error: call to undeclared library function 'vfork' with type 'int (void)'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
libfn73c23_1.c:1: error: call to undeclared library function 'acosf' with type 'float (float)'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
libfn73c23_2.c:1: error: call to undeclared library function 'cabs' with type 'double (_Complex double)'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
libfn73c23_3.c:1: error: call to undeclared library function 'strlen' with type '__size_t (const char *)' (aka 'unsigned long (const char *)'); ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
libfn73c23_4.c:1: error: call to undeclared library function 'printf' with type 'int (const char *, ...)'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]"
# AN ALLOCATOR THAT NOTHING DECLARES (1.6.73; ck_allocator/1): the safe part knows malloc, calloc, realloc and aligned_alloc by
# name, and `malloc();' was its `new memory given no owner', where clang names the library function -- in C an allocator is
# one that something declares; and C23's auto over two declarators of two types (ccl_auto_same/2)
check "C: an allocator that nothing declares in clang's words, and C23's auto of two types (1.6.73)" "$(n=0; for c in 'malloc()' 'calloc()' 'realloc()' 'aligned_alloc()'; do n=$((n + 1)); printf 'int main(void) { %s; return 0; }\n' "$c" > alloc73_$n.c; "$CICILI" -std=c17 -fsyntax-only alloc73_$n.c 2>&1 | grep -m1 error; done; printf 'int main(void) { auto a = 1, b = 2.0; return a + (int)b; }\n' > auto73.c; "$CICILI" -std=c23 -fsyntax-only auto73.c 2>&1 | grep -m1 error; printf 'int main(void) { auto a = 1, b = 2; return a + b - 3; }\n' > auto73ok.c; "$CICILI" -std=c23 -fsyntax-only auto73ok.c 2>&1; echo "auto73ok: $?")" "alloc73_1.c:1: error: call to undeclared library function 'malloc' with type 'void *(__size_t)' (aka 'void *(unsigned long)'); ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
alloc73_2.c:1: error: call to undeclared library function 'calloc' with type 'void *(__size_t, __size_t)' (aka 'void *(unsigned long, unsigned long)'); ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
alloc73_3.c:1: error: call to undeclared library function 'realloc' with type 'void *(void *, __size_t)' (aka 'void *(void *, unsigned long)'); ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
alloc73_4.c:1: error: call to undeclared library function 'aligned_alloc' with type 'void *(__size_t, __size_t)' (aka 'void *(unsigned long, unsigned long)'); ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
auto73.c:1: error: 'auto' deduced as 'int' in declaration of 'a' and deduced as 'double' in declaration of 'b'
auto73ok: 0"
# A SWITCH'S LABELS, A LABEL TWICE, A DECLARATOR'S FAULTS, A FUNCTION'S CONFLICTING TYPES AND C'S WORDS OF AN INTEGER FOR A
# POINTER (1.6.77): a case and a default with no switch, two defaults, a case of no constant or of a floating one, a label
# twice, an array of functions, a function that returns an array, a block's extern with an initializer, a register
# variable's address, a function declared again with another type, and an integer for a pointer with clang's hint and flag
check "C: a switch's labels, a label twice, a declarator's faults, conflicting types and an integer for a pointer, in clang's words (1.6.77)" "$(n=0; for body in 'int main(void) { case 1: return 0; }' 'int main(void) { int x = 1; default: return x; }' 'int main(void) { int x = 1; switch (x) { default: break; default: break; } return 0; }' 'int main(void) { int x = 1, y = 2; switch (x) { case y: break; } return 0; }' 'int main(void) { int x = 2; switch (x) { case 1.5: break; } return 0; }' 'int main(void) { L: ; L: ; return 0; }' 'int f[2](void);\nint main(void) { return 0; }' 'int f(void)[2];\nint main(void) { return 0; }' 'int main(void) { extern int a = 1; return a; }' 'int main(void) { register int r = 1; int *p = &r; return *p; }' 'int f(int a, int b);\nint f(int a, int b, int c) { return a; }\nint main(void) { return f(1, 2, 3); }' 'int f(int a, int b);\nint f(int a) { return a; }\nint main(void) { return f(1); }' 'int f(int a);\ndouble f(int a) { return a; }\nint main(void) { return (int)f(1); }' 'int main(void) { int a[2] = {1, 2}; int b = a; return b; }' 'int main(void) { int v = 1; int *p = &v; int b = p; return b; }' 'int main(void) { int a[2] = {1, 2}; int b; b = a; return b; }' 'int f(int);\nint main(void) { int a[2] = {1, 2}; return f(a); }' 'int main(void) { const int v = 1; const int *p = &v; int b = p; return b; }' 'int main(void) { int v = 1; int *p; p = v; return *p; }' 'int main(void) { long v = 1; int *p; p = v; return *p; }' 'int f(int *p);\nint main(void) { int v = 1; return f(v); }' 'int *g(void) { static int v = 1; return v; }\nint main(void) { return *g(); }' 'struct S { int v; };\nint main(void) { struct S s = {1}; int *p = s.v; return *p; }' 'int main(void) { int a[2] = {1, 2}; int *q = a[0]; return *q; }'; do n=$((n + 1)); printf '%b\n' "$body" > decl77_$n.c; "$CICILI" -std=c17 -fsyntax-only decl77_$n.c 2>&1 | grep -m1 error; done)" "decl77_1.c:1: error: 'case' statement not in switch statement
decl77_2.c:1: error: 'default' statement not in switch statement
decl77_3.c:1: error: multiple default labels in one switch
decl77_4.c:1: error: expression is not an integer constant expression
decl77_5.c:1: error: integer constant expression must have integer type, not 'double'
decl77_6.c:1: error: redefinition of label 'L'
decl77_7.c:1: error: 'f' declared as array of functions of type 'int (void)'
decl77_8.c:1: error: function cannot return array type 'int[2]'
decl77_9.c:1: error: declaration of block scope identifier with linkage cannot have an initializer
decl77_10.c:1: error: address of register variable requested
decl77_11.c:2: error: conflicting types for 'f'
decl77_12.c:2: error: conflicting types for 'f'
decl77_13.c:2: error: conflicting types for 'f'
decl77_14.c:1: error: incompatible pointer to integer conversion initializing 'int' with an expression of type 'int[2]' [-Wint-conversion]
decl77_15.c:1: error: incompatible pointer to integer conversion initializing 'int' with an expression of type 'int *'; dereference with * [-Wint-conversion]
decl77_16.c:1: error: incompatible pointer to integer conversion assigning to 'int' from 'int[2]' [-Wint-conversion]
decl77_17.c:2: error: incompatible pointer to integer conversion passing 'int[2]' to parameter of type 'int' [-Wint-conversion]
decl77_18.c:1: error: incompatible pointer to integer conversion initializing 'int' with an expression of type 'const int *' [-Wint-conversion]
decl77_19.c:1: error: incompatible integer to pointer conversion assigning to 'int *' from 'int'; take the address with & [-Wint-conversion]
decl77_20.c:1: error: incompatible integer to pointer conversion assigning to 'int *' from 'long' [-Wint-conversion]
decl77_21.c:2: error: incompatible integer to pointer conversion passing 'int' to parameter of type 'int *'; take the address with & [-Wint-conversion]
decl77_22.c:1: error: incompatible integer to pointer conversion returning 'int' from a function with result type 'int *'; take the address with & [-Wint-conversion]
decl77_23.c:2: error: incompatible integer to pointer conversion initializing 'int *' with an expression of type 'int'; take the address with & [-Wint-conversion]
decl77_24.c:1: error: incompatible integer to pointer conversion initializing 'int *' with an expression of type 'int'; take the address with & [-Wint-conversion]"
# STATEMENTS THAT C REFUSES, IN CLANG'S WORDS (1.6.76): the address of an rvalue, a return's value against its function's result,
# a case value twice, a break or a continue with no loop, an undeclared label, a name declared twice in one block and a
# parameter's, an array of a negative size, a member that its object's type does not have, an array assigned or stepped
check "C: the address of an rvalue, a return against its function, a case value twice, a jump with no target, a name declared twice, a negative size, a member reference, an array assigned, in clang's words (1.6.76)" "$(n=0; for body in 'int main(void) { int *p = &5; return *p; }' 'int main(void) { int x = 1; int *p = &(x + 1); return *p; }' 'int main(void) { double *p = &1.5; return (int)*p; }' 'int f(void) { return; }\nint main(void) { return f(); }' 'void f(void) { return 5; }\nint main(void) { f(); return 0; }' 'int main(void) { int x = 1; switch (x) { case 1: return 1; case 1: return 2; } return 0; }' 'enum E { A, B };\nint f(enum E e) {\n  switch (e) {\n  case A: return 1;\n  case A: return 2;\n  default: return 0;\n  }\n}\nint main(void) { return f(B); }' 'int f(int e) {\n  switch (e) {\n  case 2: return 0;\n  case 1: return 1;\n  case 2: return 2;\n  case 1: return 3;\n  default: return 0;\n  }\n}\nint main(void) { return f(1); }' 'int f(unsigned e) {\n  switch (e) {\n  case -1: return 0;\n  case 4294967295u: return 1;\n  default: return 0;\n  }\n}\nint main(void) { return f(1); }' 'int main(void) { break; return 0; }' 'int f(int x) {\n  while (x) { break; }\n  if (x) { break; }\n  return 0;\n}\nint main(void) { return f(1); }' 'int main(void) {\n  return 0;\n  break;\n}' 'int main(void) { continue; return 0; }' 'int f(int x) {\n  switch (x) {\n  case 1: continue;\n  }\n  return 0;\n}\nint main(void) { return f(1); }' 'int main(void) {\n  return 0;\n  continue;\n}' 'int main(void) { goto nowhere; return 0; }' 'int f(int x) {\n  if (x) goto b;\n  goto a;\n  return 0;\n}\nint main(void) { return f(1); }' 'int main(void) {\n  return 0;\n  goto z;\n}' 'int main(void) { int a = 1; int a = 2; return a; }' 'int f(int a) { int a = 2; return a; }\nint main(void) { return f(1); }' 'int main(void) { static int a; static int a; extern int b; extern int b; typedef int T; typedef int T; return 0; }' 'int f(int a, int a) { return a; }\nint main(void) { return f(1, 2); }' 'int main(void) { int a[-1]; return 0; }' 'struct S { int a[-1]; };\nint g[-2];\nint main(void) { int b[2][-3]; int (*p)[-4]; return 0; }' 'void f(int a[-1]) { }\ntypedef int T[-2];\nint main(void) { return 0; }' 'int main(void) {\n  int x = 1;\n  struct S { int a[1 - 2]; } s;\n  return 0;\n}' 'int main(void) { int x; x.y = 1; return 0; }' 'struct S { int v; };\nint main(void) { struct S *p = 0; return p.v; }' 'int main(void) { int y = 0; int *x = &y; return x->v; }' 'struct S { int v; };\nint main(void) { struct S s = {1}; return s.nope; }' 'int main(void) { int a[2]; a = 0; return 0; }' 'struct S { int a[2]; };\nint main(void) { struct S s, t; s.a = t.a; return 0; }' 'int main(void) { int a[2]; a += 1; return 0; }' 'int main(void) { int a[2]; a++; return 0; }'; do n=$((n + 1)); printf '%b\n' "$body" > stmt76_$n.c; "$CICILI" -std=c17 -fsyntax-only stmt76_$n.c 2>&1 | grep -m1 error; done)" "stmt76_1.c:1: error: cannot take the address of an rvalue of type 'int'
stmt76_2.c:1: error: cannot take the address of an rvalue of type 'int'
stmt76_3.c:1: error: cannot take the address of an rvalue of type 'double'
stmt76_4.c:1: error: non-void function 'f' should return a value [-Wreturn-mismatch]
stmt76_5.c:1: error: void function 'f' should not return a value [-Wreturn-mismatch]
stmt76_6.c:1: error: duplicate case value '1'
stmt76_7.c:5: error: duplicate case value 'A'
stmt76_8.c:6: error: duplicate case value '1'
stmt76_9.c:4: error: duplicate case value '4294967295'
stmt76_10.c:1: error: 'break' statement not in loop or switch statement
stmt76_11.c:3: error: 'break' statement not in loop or switch statement
stmt76_12.c:3: error: 'break' statement not in loop or switch statement
stmt76_13.c:1: error: 'continue' statement not in loop statement
stmt76_14.c:3: error: 'continue' statement not in loop statement
stmt76_15.c:3: error: 'continue' statement not in loop statement
stmt76_16.c:1: error: use of undeclared label 'nowhere'
stmt76_17.c:2: error: use of undeclared label 'b'
stmt76_18.c:3: error: use of undeclared label 'z'
stmt76_19.c:1: error: redefinition of 'a'
stmt76_20.c:1: error: redefinition of 'a'
stmt76_21.c:1: error: redefinition of 'a'
stmt76_22.c:1: error: redefinition of parameter 'a'
stmt76_23.c:1: error: 'a' declared as an array with a negative size
stmt76_24.c:1: error: 'a' declared as an array with a negative size
stmt76_25.c:1: error: 'a' declared as an array with a negative size
stmt76_26.c:3: error: 'a' declared as an array with a negative size
stmt76_27.c:1: error: member reference base type 'int' is not a structure or union
stmt76_28.c:2: error: member reference type 'struct S *' is a pointer; did you mean to use '->'?
stmt76_29.c:1: error: member reference base type 'int' is not a structure or union
stmt76_30.c:2: error: no member named 'nope' in 'struct S'
stmt76_31.c:1: error: array type 'int[2]' is not assignable
stmt76_32.c:2: error: array type 'int[2]' is not assignable
stmt76_33.c:1: error: invalid operands to binary expression ('int[2]' and 'int')
stmt76_34.c:1: error: cannot increment value of type 'int[2]'"
# A CALL OF AN OBJECT THAT IS NO FUNCTION AND A GLOBAL'S INITIALIZER THAT NAMES WHAT NOTHING DECLARES (1.6.74; ir_uncallable/2,
# ir_ginit_undeclared/2): `x(2)' of a local, a global, an enumerator, a parameter, a pointer to an object and a text were `not
# lowered yet: call(id(x))', and `int g = undeclared_thing;' and an array's item of it `global_init(...)' at no line
check "C: a call of an object that is no function and a global's initializer that names what nothing declares, in clang's words (1.6.74)" "$(n=0; for src in 'int main(void) { int x = 1; return x(2); }' 'int g = 3;\nint main(void) { return g(2); }' 'enum E { e1 = 2 };\nint main(void) { return e1(1); }' 'int f(double d) { return d(1); }\nint main(void) { return f(1.0); }' 'int main(void) { int v = 0; int *p = &v; return p(1); }' 'int main(void) { const char *s = "x"; return s(1); }' 'int g = undeclared_thing;\nint main(void) { return g; }' 'static int t[2] = { 1, undeclared_thing };\nint main(void) { return t[0]; }'; do n=$((n + 1)); printf "$src\n" > call74_$n.c; "$CICILI" -std=c17 -fsyntax-only call74_$n.c 2>&1 | grep -m1 error; done)" "call74_1.c:1: error: called object type 'int' is not a function or function pointer
call74_2.c:2: error: called object type 'int' is not a function or function pointer
call74_3.c:2: error: called object type 'int' is not a function or function pointer
call74_4.c:1: error: called object type 'double' is not a function or function pointer
call74_5.c:1: error: called object type 'int *' is not a function or function pointer
call74_6.c:1: error: called object type 'const char *' is not a function or function pointer
call74_7.c:1: error: use of undeclared identifier 'undeclared_thing'
call74_8.c:1: error: use of undeclared identifier 'undeclared_thing'"
check "vectors by value cross the ABI both ways, as clang has it" "$(clang -c "$R/link/vec_helper.c" -o vec_helper.o && "$CICILI" "$R/link/vec_main.c" vec_helper.o -o vec && ./vec > vec.out && "$CICILI" -c "$R/link/vec_helper.c" -o vec_helper_ours.o && clang "$R/link/vec_main.c" vec_helper_ours.o -o vec_rev && ./vec_rev > vec_rev.out && clang "$R/link/vec_main.c" "$R/link/vec_helper.c" -o vec_ref && ./vec_ref > vec_ref.out && cmp -s vec.out vec_ref.out && cmp -s vec_rev.out vec_ref.out && echo same && wc -l < vec.out | tr -d ' ')" "same
4"   # 0.162: 8- and 16-byte vectors, a struct of a vector, nine vectors, va_arg of a vector, both ways (test/c/link/vec_*.c)
# the decimal floating types (0.129) as gcc passes them -- clang has none: values, structs and a variadic call, both ways
if printf '_Decimal64 x = 1.0dd;\n' | gcc -x c -c -o /dev/null - 2>/dev/null; then
check "decimal values cross the ABI both ways, as gcc has it" "$(gcc -c "$R/link/dec_helper.c" -o dec_helper.o && "$CICILI" "$R/link/dec_main.c" dec_helper.o -o dec && ./dec > dec.out && "$CICILI" -c "$R/link/dec_helper.c" -o dec_helper_ours.o && gcc "$R/link/dec_main.c" dec_helper_ours.o -o dec_rev && ./dec_rev > dec_rev.out && gcc "$R/link/dec_main.c" "$R/link/dec_helper.c" -o dec_ref && ./dec_ref > dec_ref.out && cmp -s dec.out dec_ref.out && cmp -s dec_rev.out dec_ref.out && echo same && wc -l < dec.out | tr -d ' ')" "same
2"
check "a long double constant converted to a decimal type folds as gcc folds it" "$("$CICILI" "$R/link/decld.c" -o decld && ./decld > decld.out && gcc -w "$R/link/decld.c" -o decld_ref && ./decld_ref > decld_ref.out && cmp -s decld.out decld_ref.out && echo same && wc -l < decld.out | tr -d ' ')" "same
12"   # 0.154: LDBL_MAX, LDBL_MIN, 0.1L, 1.0L / 3.0L ... from the long double's exact value; it was refused while the literal held a double's value
check "the compiler's decimal runtime answers as libgcc's, bit for bit" "$("$CICILI" -c -std=c23 -O1 "$ROOT/module/bidrt.c" -o bidrt.o && gcc -std=gnu2x -O1 -w "$R/link/decrt.c" bidrt.o -o decrt && ./decrt 3000 | tail -1)" "0 of 549760 differ, 110 routines"   # 0.243: module/bidrt.c as cicilang compiles it, every routine the lowering calls, against libgcc's of the same name (test/c/link/decrt.c)
else echo "skip  decimal values across the ABI: no gcc with decimal floating types"; echo "skip  a long double constant to a decimal type: no gcc with decimal floating types"; echo "skip  the decimal runtime against libgcc's: no gcc with decimal floating types"; fi
check "-I adds to the inclusion path (a typedef from box.h)" "$("$CICILI" -I "$R/inc" "$R/inc/uses_box.c" -o boxed && ./boxed)" "42"
check "-shared -O1 makes a library" "$("$CICILI" -shared -O1 "$R/link/lib.c" -o libtwice.$SO && file libtwice.$SO | grep -c "$SOTEXT")" "1"
printf '#warning mind the gap\nint main(void) { return 3; }\n' > warn.c
check "#warning in the file is printed in clang's words, and is no error; a second build, which the store would serve, prints it again, and -w prints none (1.6.102)" "$("$CICILI" warn.c -o warn 2>&1 >/dev/null | head -1; "$CICILI" warn.c -o warn 2>&1 >/dev/null | head -1; "$CICILI" -w warn.c -o warn 2>&1 | head -1; ./warn; echo "exit $?")" "warn.c:1: warning: mind the gap [-W#warnings]
warn.c:1: warning: mind the gap [-W#warnings]
exit 3"
printf '#error not here\nint main(void) { return 0; }\n' > err.c
errout=$("$CICILI" err.c -o err 2>&1 >/dev/null); errcode=$?
check "#error in the file is a diagnostic, exit 1" "$(echo "$errout" | head -1; echo "exit $errcode")" "err.c:1: error: not here
exit 1"
printf 'struct S { int a; _Static_assert(sizeof(int) == 8, "eight"); };\nint main(void) { return 0; }\n' > sasm.c
sasmout=$("$CICILI" sasm.c -o sasm 2>&1 >/dev/null); sasmcode=$?
check "a false static assertion among a struct's members is an error" "$(echo "$sasmout" | head -1; echo "exit $sasmcode")" "sasm.c:1: error: static assertion failed: eight
exit 1"   # 0.205: a static_assert-declaration is a struct-declaration (C11 6.7.2.1/1); it was a syntax error
printf 'int n = 1;\n_Static_assert(n == 1, "constant");\nint main(void) { return 0; }\n' > sanf.c
sanfout=$("$CICILI" sanf.c -o sanf 2>&1 >/dev/null); sanfcode=$?
check "a static assertion whose condition does not fold is an error, in clang's words (0.257)" "$(echo "$sanfout" | head -1; echo "exit $sanfcode")" "sanf.c:2: error: static assertion expression is not an integral constant expression
exit 1"   # it passed unasked: a condition that does not fold was no failure
ctout=$("$CICILI" -fsyntax-only "$R/ctext_bad.c" 2>&1); ctcode=$?
check "a C text that does not read: the macro's call, the macro, its file, the text's own line (0.260)" "$(echo "$ctout" | sed "s|$R/||g"; echo "exit $ctcode")" "ctext_bad.c:2: error: in the expansion of macro 'bad_items': C text: the text does not read as file-scope items (its line 3)
ctext_bad.c:2: note: the macro is bad_items in ctext.pl, called on int(0)
cicilang: 1 error(s)
exit 1"
printf 'int twice_h(int x) { return 2 * x; }\n' > absh.h
printf '#include <stdio.h>\n#include "%s/absh.h"\nint main(void) { printf("%%d\\n", twice_h(21)); return 0; }\n' "$(pwd)" > absinc.c
check "an #include of an absolute path finds the file, as clang does (0.260)" "$("$CICILI" absinc.c -o absinc 2>&1 && ./absinc)" "42"   # the path was joined to the includer's directory: the header was never read, and the build failed later at undeclared(twice_h)
check "two units that both make vector<int> link: its functions linkonce_odr, one kept (0.261)" "$("$CICILI" "$R/link/inst_a.c" "$R/link/inst_b.c" -o inst 2>&1 && ./inst)" "5 7 6"   # each unit defines vector_int_push, _at and _len; plain definitions would be duplicate symbols at the link
check "two units over <vector.pl> link, each with the functions of vector<int> that it calls, one kept of what both made (0.274)" "$("$CICILI" "$R/link/vec_a.c" "$R/link/vec_b.c" -o vecab 2>&1 && ./vecab)" "6 9 7 6"
check "two units over <memory.pl> share the program's pool: a handle one made, cloned in the other (1.6.5)" "$("$CICILI" "$R/link/sp_a.c" "$R/link/sp_b.c" -o spab 2>&1 && ./spab)" "a 5 1
b 17
count 2 1"   # the review's r15: through 1.6.4 each unit had its own pool, the linker kept one unit's `unique', and the other's call aborted
check "... in the other order, and in C++ (1.6.5)" "$("$CICILI" "$R/link/sp_b.c" "$R/link/sp_a.c" -o spba 2>&1 && ./spba; "$ROOT/bin/cicilang++" "$R/link/sp_a.c" "$R/link/sp_b.c" -o sppp 2>&1 && ./sppp)" "a 5 1
b 17
count 2 1
a 5 1
b 17
count 2 1"
check "the pool of shared_ptr<int> and its lock are linkonce_odr globals, the program's and not each unit's (1.6.5)" "$("$CICILI" -S -emit-llvm "$R/link/sp_b.c" -o spb.ll 2>&1 && grep -c -e '^@shared_ptr_int_pool = linkonce_odr global' -e '^@shared_ptr_int_pool_lock = linkonce_odr global' spb.ll)" "2"
lpout=$("$CICILI" "$R/lit_noplace.c" -o litnp 2>&1); lpcode=$?
check "a list literal where no place gives it a type, a conditional's branch, is refused by name (0.263)" "$(echo "$lpout" | sed "s|$R/||g"; echo "exit $lpcode")" "lit_noplace.c:8: error: not lowered yet: list_literal_with_no_type_given (function main)
lit_noplace.c:8: note: expanded from macro 'vector' on int
cicilang: 1 error(s)
exit 1"
upout=$("$CICILI" "$R/unread_place.c" -o unrp 2>&1); upcode=$?
check "an argument taken unread that does not read where the macro's text puts it is refused at the call, the note naming the argument by its text (0.264)" "$(echo "$upout" | sed "s|$R/||g"; echo "exit $upcode")" "unread_place.c:3: error: in the expansion of macro 'plus_one': C text: an argument taken unread does not read where the text puts it, in an expression
unread_place.c:3: note: the macro is plus_one in unread_bad.pl, called on unread('int z')
cicilang: 1 error(s)
exit 1"
bpout=$("$CICILI" "$R/safe/borrow_after_push.c" -o bap 2>&1); bpcode=$?
check "a borrow of a vector's buffer used after a push, which may realloc it, is refused at its line, in words of its own (0.265)" "$(echo "$bpout" | sed "s|$R/safe/||g"; echo "exit $bpcode")" "borrow_after_push.c:10: error: use of a borrow after a call that may replace its owner: 'p' in borrowed_from('v.data') (function main)
cicilang: 1 error(s)
exit 1"
opout=$("$CICILI" "$R/op_undefined.c" -o opu 2>&1); opcode=$?
check "an operator that the instance's type macro does not define is refused at its line, the function it would call named (0.266)" "$(echo "$opout" | sed "s|$R/||g"; echo "exit $opcode")" "op_undefined.c:5: error: macro: the operator * of pt_double is not defined: its type macro defines no pt_double_mul
cicilang: 1 error(s)
exit 1"
iaout=$("$CICILI" "$R/safe/index_after_insert.c" -o iai 2>&1); iacode=$?
check "a place that a dictionary's [] answers, kept and read after an insertion that may realloc the buffer, is refused at its line (0.266)" "$(echo "$iaout" | sed "s|$R/safe/||g"; echo "exit $iacode")" "index_after_insert.c:13: error: use of a borrow after a call that may replace its owner: 'p' in borrowed_from('m.vals') (function main)
cicilang: 1 error(s)
exit 1"
cat > defs.c <<'EOF2'
#include <stdio.h>
#include <assert.h>
int main(void) {
#ifdef GREETING
  printf("%s\n", GREETING);
#endif
#ifdef GONE
  printf("gone is here\n");
#endif
  printf("%d %d\n", SQUARE(7), LEVEL);
  assert(LEVEL == 0);
  printf("after\n");
  return 0;
}
EOF2
check "-D and -U define and undefine before every file, <assert.h>'s NDEBUG among them" "$("$CICILI" -DGREETING='"hi"' '-DSQUARE(x)=((x)*(x))' -DLEVEL=3 -DNDEBUG -DGONE -UGONE defs.c -o defs && ./defs)" "hi
49 3
after"
# UNDER -DNDEBUG AN `#undef NDEBUG' BEFORE <assert.h> ASSERTS AGAIN (C17 7.2/1; 0.221): the header's own read sees no NDEBUG
cat > ndebugundef.c <<'EOF2'
#undef NDEBUG
#include <assert.h>
#include <stdio.h>
int main(void) { printf("before\n"); fflush(stdout); assert(1 == 2); printf("after\n"); return 0; }
EOF2
check "-DNDEBUG: an #undef NDEBUG before <assert.h> asserts again" "$("$CICILI" -DNDEBUG ndebugundef.c -o ndebugundef && { ( ./ndebugundef ) 2>/dev/null; echo "exit $?"; })" "before
exit 134"
check "-E: a floating literal's text reads back as the same value, as clang reads the source" "$(printf 'int printf(const char *, ...);\nint main(void) {\n  double a = __DBL_MAX__, b = 1.5e308, c = 0.30000000000000004, d = 2.2250738585072014e-308, e = 4.9406564584124654e-324, f = 1e999;\n  float g = __FLT_MAX__, h = 1.17549435e-38f;\n  printf("%%a %%a %%a %%a %%a %%a %%a %%a\\n", a, b, c, d, e, f, (double) g, (double) h);\n  return 0;\n}\n' > et.c; "$CICILI" -E et.c -o et.e.c && clang -w et.e.c -o ete && ./ete > ete.out && clang -w et.c -o etr && ./etr > etr.out && cmp -s ete.out etr.out && echo same)" "same"
check "-E: a long double literal's text reads back as the same value, as clang reads the source" "$(printf 'int printf(const char *, ...);\nint main(void) {\n  long double a = __LDBL_MAX__, b = __LDBL_MIN__, c = __LDBL_DENORM_MIN__, d = 0.1L, e = 0x1.8p1L, f = 1e999L;\n  _Complex long double g = 0.1Li;\n  printf("%%La %%La %%La %%La %%La %%La %%La\\n", a, b, c, d, e, f, __imag__ g);\n  return 0;\n}\n' > etl.c; "$CICILI" -E etl.c -o etl.e.c && clang -w etl.e.c -o etle && ./etle > etle.out && clang -w etl.c -o etlr && ./etlr > etlr.out && cmp -s etle.out etlr.out && echo same)" "same"   # 0.154: the text kept, where -E spelled the double the literal held
check "-ast-dump prints the unit" "$("$CICILI" -ast-dump "$R/run/forty2.c" | grep -c '^unit(\[function(')" "1"
DD=$(command -v llvm-dwarfdump || echo "${LLVM:-/usr/lib/llvm-18}/bin/llvm-dwarfdump")   # -g (0.128): the line table, read by LLVM's own reader
# MACH-O KEEPS THE DWARF IN THE OBJECTS (0.224): a Mac's link writes a debug map that names them, for a debugger and for
# dsymutil to gather the DWARF from; since 0.245 cicilang keeps them where the map names them (~/.cicilang/objects), so on
# a Mac a check of a program's DWARF reads the object its debug map names (`nm -pa': its OSO entry); ELF's link carries it
dw() {   # dw PROGRAM SOURCE FLAGS...: the file whose DWARF a -g check of PROGRAM reads
  _dw_p=$1
  case $(uname -s) in Darwin) nm -pa "$_dw_p" | awk '/ OSO /{print $NF; exit}' ;; *) echo "$_dw_p" ;; esac
}
case $(uname -s) in
  Darwin) check "-g on a Mac: the link's debug map names the object it read, kept for the debugger (0.245)" "$("$CICILI" -g "$R/run/forty2.c" -o dbgmap > /dev/null 2>&1 && o=$(dw dbgmap) && [ -f "$o" ] && "$DD" --debug-line "$o" | grep -q forty2.c && echo kept)" "kept" ;;
  *) echo "skip  -g on a Mac: the debug map's objects (ELF's link carries the DWARF over)" ;;
esac
check "-g: line tables, a line per statement, the file named" "$(printf '#include <stdio.h>\n\nstatic int twice(int x) {\n  int y = x * 2;\n  return y;\n}\n\nint main(void) {\n  int a = twice(21);\n  printf("%%d\\n", a);\n  return 0;\n}\n' > dbg.c; "$CICILI" -g dbg.c -o dbg && ./dbg && f=$(dw dbg dbg.c -g) && "$DD" --debug-line "$f" | grep -c 'name: "dbg.c"' && "$DD" --debug-line "$f" | awk '/^0x/ { print $2 }' | sort -n -u | tr '\n' ' ')" "42
1
3 4 5 8 9 10 11 "
# ON APPLE SILICON THE COLUMNS ARE READ FROM x86-64 OBJECTS (0.247): arm64's instruction selection joins an `if''s compare to
# its branch, at the branch's column, which clang 18 and Apple's clang 17 put at the condition's first token and clang 21 and 22
# at its operator, as this compiler does (0.225) -- a line table there shows clang's version, not the columns; x86-64 keeps the
# compare a row of its own, as on the other machines
case $(uname -s)/$(uname -m) in Darwin/arm64) DT=--target=x86_64-apple-macos ;; *) DT= ;; esac
check "-g: each expression's column is one clang's line table has for it (a name, an operator, a call, a condition, a loop, a return)" "$(printf '#include <stdio.h>\nstatic int twice(int x) {\n  int y = x * 2;\n  return y;\n}\nint main(int argc, char **argv) {\n  int s = 0;\n  for (int i = 0; i < argc; i++) s += twice(i);\n  if (s > 3) printf("big %%d\\n", s); else printf("small %%d\\n", s);\n  return 0;\n}\n' > dbgc.c; "$CICILI" $DT -g -c dbgc.c -o dbgc.o && clang $DT -g -O0 -c dbgc.c -o dbgc_ref.o &&"$DD" --debug-line dbgc.o | awk '/^0x/ && $3 > 0 { print $2 ":" $3 }' | LC_ALL=C sort -u > dbgc.ours && "$DD" --debug-line dbgc_ref.o | awk '/^0x/ { print $2 ":" $3 }' | LC_ALL=C sort -u > dbgc.ref && echo "$(LC_ALL=C comm -23 dbgc.ours dbgc.ref | wc -l | tr -d ' ') $(wc -l < dbgc.ours | tr -d ' ')")" "0 20"   # 0.161: none outside clang's, ten of them, a statement's column each; every location was column 1. 0.242: twenty, an expression's own column each
check "-g: the variables and their types, as DWARF describes them" "$(printf 'enum color { RED, GREEN = 5 };\nstruct point { int x; double y; };\nint g = 3;\nint main(void) {\n  struct point p = {1, 2.5};\n  enum color c = GREEN;\n  return p.x + c - 6 + g - 3;\n}\n' > dbgv.c; "$CICILI" -g dbgv.c -o dbgv && ./dbgv && "$DD" --debug-info "$(dw dbgv dbgv.c -g)" | awk '/DW_AT_name/ { gsub(/[()"]/, "", $2); print $2 }' | LC_ALL=C sort -u | tr '\n' ' ')" "GREEN RED c color dbgv.c double g int main p point x y "
check "-gline-tables-only: the lines and no variable" "$("$CICILI" -gline-tables-only dbgv.c -o dbgl && ./dbgl && "$DD" --debug-info "$(dw dbgl dbgv.c -gline-tables-only)" | grep -c 'DW_TAG_variable')" "0"
# -fdebug-macro's macros are DWARF 5's .debug_macro, and on a Mac DWARF 4's .debug_macinfo (0.225): LLVM's DWARF 5 macros
# crash on Mach-O, clang 21's for macOS 15 and later too
case $(uname -s) in Darwin) MK=MACINFO; MD=define; MU=undef ;; *) MK=MACRO; MD=define_strx; MU=undef_strx ;; esac
check "-g -fdebug-macro: each file's macros at their lines, as clang has them" "$(printf '#define TWICE(x) ((x) * 2)\n#define LIMIT 10\n' > dm.h; printf '#include "dm.h"\n#define FOO 42\n#undef LIMIT\n#define LIMIT 20\nint g = FOO + LIMIT;\nint main(void) { return TWICE(g) - 124; }\n' > dm.c; "$CICILI" -g -fdebug-macro -c dm.c -o dm.o && "$DD" --debug-macro dm.o | awk '/lineno: 0 / { z++ } /lineno: [1-9]|end_file/ { sub(/ filenum: [0-9]+/, ""); gsub(/^ +/, ""); printf "%s|", $0 } END { print (z > 300 ? "predefined" : "few") }')" "DW_${MK}_start_file - lineno: 1|DW_${MK}_${MD} - lineno: 1 macro: TWICE(x) ((x) * 2)|DW_${MK}_${MD} - lineno: 2 macro: LIMIT 10|DW_${MK}_end_file|DW_${MK}_${MD} - lineno: 2 macro: FOO 42|DW_${MK}_${MU} - lineno: 3 macro: LIMIT|DW_${MK}_${MD} - lineno: 4 macro: LIMIT 20|DW_${MK}_end_file|predefined"
check "-g: a function and an object a header defines are described in the header (0.213)" "$(printf 'static int hd_n = 41;\nstatic inline int hd(int x) {\n  return x + 1;\n}\n' > dbgh.h; printf '#include %s\nint main(void) {\n  return hd(hd_n) - 42;\n}\n' '"dbgh.h"' > dbgh.c; "$CICILI" -g dbgh.c -o dbgh && ./dbgh && "$DD" --debug-info "$(dw dbgh dbgh.c -g)" | grep -A3 'DW_AT_name.*"hd' | grep -c 'decl_file.*dbgh.h')" "2"
check "-g: a static local in a nested block -- an if, a loop, a switch, two blocks of one name, an array -- is its function's variable, as clang's (0.294): LLVM's DWARF writer died of SIGSEGV on one in a block's scope" "$(printf '#include <stdio.h>\nstatic int f(int n) {\n  static int top = 1;\n  if (n > 0) {\n    static int count = 0;\n    count += n;\n    top += count;\n  }\n  for (int i = 0; i < 2; i++) {\n    static int loops;\n    loops++;\n    top += loops;\n  }\n  switch (n) {\n  case 1: { static int once = 5; top += once; break; }\n  default: break;\n  }\n  { static int same = 1; top += same; }\n  { static int same = 2; top += same; }\n  { static char tab[4] = "abc"; top += tab[1]; }\n  return top;\n}\nint main(void) { printf("%%d\\n", f(1)); return 0; }\n' > dbgsl.c; "$CICILI" -g dbgsl.c -o dbgsl && ./dbgsl && "$DD" --debug-info "$(dw dbgsl dbgsl.c -g)" | awk '/DW_TAG_variable/ { v = 1; next } v && /DW_AT_name/ { n = $2 } v && /DW_AT_location.*DW_OP_addr/ { gsub(/[()"]/, "", n); printf "%s ", n; v = 0 } /DW_TAG_/ && !/DW_TAG_variable/ { v = 0 }')" "111
top count loops once same same tab "
check "-g: ... and in C++ (0.294)" "$(printf '#include <stdio.h>\nstatic int f(int n) {\n  static int top = 1;\n  if (n > 0) {\n    static int count = 0;\n    count += n;\n    top += count;\n  }\n  for (int i = 0; i < 2; i++) {\n    static int loops;\n    loops++;\n    top += loops;\n  }\n  switch (n) {\n  case 1: { static int once = 5; top += once; break; }\n  default: break;\n  }\n  { static int same = 1; top += same; }\n  { static int same = 2; top += same; }\n  { static char tab[4] = "abc"; top += tab[1]; }\n  return top;\n}\nint main(void) { printf("%%d\\n", f(1)); return 0; }\n' > dbgslpp.cpp; "$ROOT/bin/cicilang++" -g -c dbgslpp.cpp -o dbgslpp.o && "$DD" --debug-info dbgslpp.o | awk '/DW_TAG_variable/ { v = 1; next } v && /DW_AT_name/ { n = $2 } v && /DW_AT_location.*DW_OP_addr/ { gsub(/[()"]/, "", n); printf "%s ", n; v = 0 } /DW_TAG_/ && !/DW_TAG_variable/ { v = 0 }')" "top count loops once same same tab "
check "the last -std wins, its level and its mode, as clang: -std=c17 -std=gnu17 builds GNU's, -std=gnu17 -std=c17 ISO's, each its own IR in the store (0.214)" "$(printf '#ifdef __STRICT_ANSI__\nint main(void) { return 3; }\n#elif defined(__APPLE__)\nint main(void) { return 2; }\n#else\nint main(void) { return linux + unix; }\n#endif\n' > lastd.c; { "$CICILI" -std=c17 -std=gnu17 lastd.c -o lastd1 && ./lastd1; echo "$?"; "$CICILI" -std=gnu17 -std=c17 lastd.c -o lastd2 && ./lastd2; echo "$?"; } | tr '\n' ' ')" "2 3 "   # a Mac's GNU mode predefines neither linux nor unix, as clang's Darwin (0.224)
check "-g: a C++ static data member is declared in its class" "$(printf 'struct S {\n  static int count;\n  int v;\n};\nint S::count = 7;\nint main() {\n  S s{2};\n  return s.v + S::count - 9;\n}\n' > dbgs.cpp; "$ROOT/bin/cicilang++" -g -c dbgs.cpp -o dbgs.o && "$DD" --debug-info dbgs.o | awk '/DW_TAG_structure_type/ { s = index($0, "DW_TAG_"); next } /DW_TAG_/ { i = index($0, "DW_TAG_"); if (s && i <= s) s = 0; if (s && /DW_TAG_variable/) v++ } /DW_AT_specification/ { sp++ } END { print v + 0, sp + 0 }')" "1 1"
check "-g: a destructor at its scope's closing brace, as clang's" "$(printf 'struct T {\n  int v;\n  ~T() { v = 0; }\n};\nint f(int k) {\n  T a{1};\n  if (k) {\n    T b{2};\n    return 5;\n  }\n  return 0;\n}\nint main() { return f(0) + f(1) - 5; }\n' > dbgd.cpp; "$ROOT/bin/cicilang++" -g -c dbgd.cpp -o dbgd.o && "$DD" --debug-line dbgd.o | awk '$1 ~ /^0x/ { if ($2 == 10) t = 1; if ($2 == 12) w = 1 } END { print (t ? "10" : "-"), (w ? "12" : "-") }')" "10 12"
# A VERBOSE TRAP UNDER -g (1.6.10): the trap's place is in an artificial function named by its two strings, inlined at the
# call's line and column, the function made once a name in the unit, as clang 22's DWARF has it (clang 19 is the first to know
# the builtin; the gates' clang is older)
check "-g: a verbose trap's place is in its artificial function __clang_trap_msg\$CATEGORY\$MESSAGE, inlined at the call's line and column, one function for two calls of its strings, a quote of the message in its name, as clang 22's (1.6.10)" "$(printf 'static int check(int v) {\n  if (v > 9) __builtin_verbose_trap("probe", "too big");\n  return v + 1;\n}\nstatic int again(int v) { if (v < 0) __builtin_verbose_trap("probe", "too big"); return v; }\nstatic int quote(int v) { if (v > 99) __builtin_verbose_trap("probe", "say \\"hi\\""); return v; }\nint main(int argc, char **argv) { (void)argv; return check(argc) + again(argc) + quote(argc) - 5; }\n' > dbgtrap.c; "$CICILI" -g -c dbgtrap.c -o dbgtrap.o && "$DD" --debug-info dbgtrap.o | awk '/DW_TAG_inlined_subroutine/ { s = 1; next } /DW_TAG_subprogram/ { p = 1; next } p && /DW_AT_name/ && /__clang_trap_msg/ { k++ } /DW_TAG_/ { p = 0 } s && /DW_AT_abstract_origin/ { n = $0; sub(/^[^"]*"/, "", n); sub(/"\)[^)]*$/, "", n) } s && /DW_AT_call_line/ { l = $2; gsub(/[()]/, "", l) } s && /DW_AT_call_column/ { c = $2; gsub(/[()]/, "", c); print n, l, c; s = 0 } END { print k + 0, "subprogram" }')" "__clang_trap_msg\$probe\$too big 2 14
__clang_trap_msg\$probe\$too big 5 38
__clang_trap_msg\$probe\$say \"hi\" 6 39
2 subprogram"
# A TRAP ENDS ITS BLOCK, A DEBUG TRAP DOES NOT (1.6.10): `llvm.trap' does not return, and the lowering's block ends in
# `unreachable' after it, as after `__builtin_unreachable()', so a phi takes no arm that ends there; after `llvm.debugtrap' the
# program goes on. Of two arms that both end, the value is `poison', in a block that nothing reaches: a phi of no entry is
# LLVM's too, so the program alone does not tell them apart
check "a trap's call ends its block in unreachable, a verbose trap's too; a debug trap's goes on; a conditional whose two arms trap makes no phi of no entry (1.6.10)" "$(printf 'int main(int argc, char **argv) {\n  (void)argv;\n  if (argc > 5) __builtin_trap();\n  if (argc > 6) __builtin_verbose_trap("c", "m");\n  if (argc > 7) __builtin_debugtrap();\n  int z = argc > 8 ? (__builtin_trap(), 1) : (__builtin_trap(), 2);\n  return z;\n}\n' > irtrap.c; "$CICILI" -S -emit-llvm irtrap.c -o irtrap.ll && awk '/call void @llvm\.trap\(\)/ { getline n; print "trap", (n ~ /^ *unreachable/ ? "ends" : "goes on") } /call void @llvm\.debugtrap\(\)/ { getline n; print "debugtrap", (n ~ /^ *unreachable/ ? "ends" : "goes on") } / = phi [^ ]+ *$/ { e++ } END { print "empty phi", e + 0 }' irtrap.ll | tr '\n' ' ')" "trap ends trap ends debugtrap goes on trap ends trap ends empty phi 0 "
# A CALL THAT DOES NOT RETURN ENDS ITS BLOCK (1.6.15): a function declared not to return -- glibc's `exit' and `abort', a
# program's `_Noreturn' one -- is called, and the block ends in `unreachable' after the call, as clang's does; the safe part
# ends the path there too (the lowering's topic), so an owner still live at the call is no leak
check "a call of a function that does not return ends its block in unreachable, as clang's (1.6.15)" "$(printf '#include <stdlib.h>\n_Noreturn static void die(int c) { exit(c); }\nint f(int x) { if (x > 0) return x; if (x < -5) abort(); if (x == -1) die(2); exit(3); }\nint main(void) { return f(1) - 1; }\n' > nr.c && "$CICILI" -S -emit-llvm nr.c -o nr.ll && clang -S -emit-llvm -O0 nr.c -o nrc.ll && for f in nr nrc; do awk '/call void @(exit|abort|die)/ { getline n; if (n ~ /unreachable/) u++ } END { printf "%d ", u + 0 }' $f.ll; done)" "4 4 "
# A FUNCTION DECLARED NOT TO RETURN THAT RETURNS (1.6.17; C17 6.7.4/8): a return of it is refused at its line, a dead one too,
# in clang's words, and its end that a path reaches at the line of the body's last statement -- clang's is the closing
# brace's, which the reader keeps under -g alone; a switch whose cases end, a goto, a longjmp, a call of a function whose
# body returns never (clang warns there, reading no body), an if and a conditional whose two arms end, and the loops that do
# not end leave no path to the end. Through 1.6.16 none was refused
nr_pre='#include <stdlib.h>\n#include <setjmp.h>\nstatic jmp_buf env;'
check "a function declared not to return that returns is refused in clang's words: a return at its line, an end at its body's last statement (1.6.17)" "$(n=0; for body in '_Noreturn void a(void) { exit(1); return; }' '_Noreturn void a(void) { while (1) { } return; }' '_Noreturn int a(void) { return 1; }' '_Noreturn void a(int x) { if (x) { return; } exit(0); }' '_Noreturn void a(void) { for (;;) { break; } }' '_Noreturn void a(void);\nvoid a(void) { }' '__attribute__((noreturn)) void a(int x) {\n    if (x)\n        exit(1);\n}' '_Noreturn void a(int x) {\n    char *p = malloc(4);\n    if (!p) exit(1);\n    p[0] = (char)x;\n    free(p);\n}' '_Noreturn void a(int x) {\n    while (x > 0) {\n        x--;\n    }\n}' '_Noreturn int a(void) { exit(1); }' '_Noreturn void a(int x) { switch (x) { case 0: exit(0); default: abort(); } }' '_Noreturn void a(void) { goto x; x: exit(0); }' '_Noreturn void a(void) { longjmp(env, 1); }' 'static void g(void) { exit(3); }\n_Noreturn void a(void) { g(); }' '_Noreturn void a(int x) { if (x) exit(1); else abort(); }' '_Noreturn void a(int x) { do { } while (1); }' '_Noreturn void a(int x) { x ? exit(1) : abort(); }'; do n=$((n + 1)); printf '%b\n%b\nint main(void) { return 0; }\n' "$nr_pre" "$body" > nr$n.c; o=$("$CICILI" -std=c17 -fsyntax-only nr$n.c 2>&1 | head -1); if [ -n "$o" ]; then echo "$o"; else echo "nr$n.c: ok"; fi; done)" "nr1.c:4: error: function 'a' declared 'noreturn' should not return
nr2.c:4: error: function 'a' declared 'noreturn' should not return
nr3.c:4: error: function 'a' declared 'noreturn' should not return
nr4.c:4: error: function 'a' declared 'noreturn' should not return
nr5.c:4: error: function declared 'noreturn' should not return
nr6.c:5: error: function declared 'noreturn' should not return
nr7.c:5: error: function declared 'noreturn' should not return
nr8.c:8: error: function declared 'noreturn' should not return
nr9.c:5: error: function declared 'noreturn' should not return
nr10.c: ok
nr11.c: ok
nr12.c: ok
nr13.c: ok
nr14.c: ok
nr15.c: ok
nr16.c: ok
nr17.c: ok"
# A LOOP WHOSE STATE DOES NOT SETTLE IN EIGHT PASSES (1.6.19): the walk of a loop's body goes on while a pass changes what the
# next one finds, eight passes at most; a loop that does not settle in eight is refused by name at its line -- eight own
# pointers that pass memory on, one a pass, need nine --, and seven, which settle in the eighth pass, are taken
lsout=$("$CICILI" -fsyntax-only "$R/loop_unsettled.c" 2>&1); lscode=$?
lsout7=$("$CICILI" -fsyntax-only "$R/loop_settled7.c" 2>&1); lscode7=$?
check "a loop whose state does not settle in eight passes is refused by name; one that settles in eight is taken (1.6.19)" "$(echo "$lsout" | sed "s|$R/||g"; echo "exit $lscode"; echo "$lsout7"; echo "exit $lscode7")" "loop_unsettled.c:8: error: not lowered yet: loop_state_unsettled (function main)
cicilang: 1 error(s)
exit 1

exit 0"
check "an unknown argument is an error, as clang says it" "$("$CICILI" --frobnicate x.c 2>&1)" "cicilang: error: unknown argument: '--frobnicate'"
check "no input files is an error" "$("$CICILI" -c 2>&1)" "cicilang: error: no input files"
check "the tie: a broken tie is refused in clang's shape" "$("$CICILI" -fsyntax-only "$R/safe/tie_arg.c" 2>&1 | head -1 | sed "s|$R/||")" "safe/tie_arg.c:4: error: value not within its tie: 'b' in call(id(gap),[id(a),id(b)]) (function main)"
check "a slot with no owner behind it is refused, in clang's shape" "$(printf '#include <stdlib.h>\nstruct s { char *q; } g;\nint main(void) { char *p = malloc(8); g.q = malloc(8); free(p); return 0; }\n' > untied.c; "$CICILI" -fsyntax-only untied.c 2>&1 | head -1)" "untied.c:3: error: no owner behind: 'g.q' in assign(=,member(id(g),q),call(id(malloc),[int(8)])) (function main)"
check "a plain pointer never consumed is refused; one freed is not" "$(printf '#include <stdlib.h>\nint main(void) { char *p = malloc(8); char *r = malloc(8); free(p); return 0; }\n' > loose.c; "$CICILI" -fsyntax-only loose.c 2>&1 | head -1)" "loose.c:2: error: plain pointer not consumed: 'r' in return(int(0)) (function main)"
check "a record where another type is needed is refused by name at its line (0.286): an assignment, an initializer, an argument and a result of another struct's type, a number where a struct is needed and a struct where a number is; a unary - and ~ over a struct, in clang's words; a struct with no tag is named so (0.288); each site in clang's words, the value's type as written (1.6.26)" "$(n=0; for body in 'static void f(struct A a, struct B b) { a = b; (void)a; }' 'static void f(struct B b) { struct A a = b; (void)a; }' 'static long f(struct B b) { return use(b); }' 'static struct A f(struct B b) { return b; }' 'static long f(void) { return use(5); }' 'static long f(struct A a) { long k = a; return k; }' 'static struct A f(struct A a) { return -a; }' 'static struct A f(struct A a) { return ~a; }' 'typedef struct { long w[1]; } U; static long f(U u) { return use(u); }'; do n=$((n + 1)); printf 'struct A { long w[1]; };\nstruct B { long w[1]; };\nstatic long use(struct A a) { return a.w[0]; }\n%s\nint main(void) { return 0; }\n' "$body" > conv$n.c; "$CICILI" -fsyntax-only conv$n.c 2>&1 | head -1; done)" "conv1.c:4: error: assigning to 'struct A' from incompatible type 'struct B'
conv2.c:4: error: initializing 'struct A' with an expression of incompatible type 'struct B'
conv3.c:4: error: passing 'struct B' to parameter of incompatible type 'struct A'
conv4.c:4: error: returning 'struct B' from a function with incompatible result type 'struct A'
conv5.c:4: error: passing 'int' to parameter of incompatible type 'struct A'
conv6.c:4: error: initializing 'long' with an expression of incompatible type 'struct A'
conv7.c:4: error: invalid argument type 'struct A' to unary expression
conv8.c:4: error: invalid argument type 'struct A' to unary expression
conv9.c:4: error: passing 'U' to parameter of incompatible type 'struct A'"
check "... and in C++, where a class is named by its own name (0.286), an assignment of a class in clang++'s words (1.6.59)" "$(printf 'struct A { long w[1]; };\nstruct B { long w[1]; };\nint main() {\n  A a = {{1}};\n  B b = {{2}};\n  a = b;\n  return 0;\n}\n' > convpp.cpp; "$ROOT/bin/cicilang++" -c convpp.cpp -o convpp.o 2>&1 | head -1)" "convpp.cpp:6: error: no viable overloaded '='"
check "a pointer where a struct is needed is refused by name at its line (0.291): a text and a struct's address handed to a struct parameter, and a pointer given back as a struct, where each went to LLVM's parser; each site in clang's words, a literal by its array's type, and clang's hint to remove the & (1.6.26)" "$(n=0; for body in 'static long f(void) { return use("abc"); }' 'static long f(struct A a) { return use(&a); }' 'static struct A f(const char *p) { return p; }'; do n=$((n + 1)); printf 'struct A { long w[1]; };\nstatic long use(struct A a) { return a.w[0]; }\n%s\nint main(void) { return 0; }\n' "$body" > ptrrec$n.c; "$CICILI" -fsyntax-only ptrrec$n.c 2>&1 | head -1; done)" "ptrrec1.c:3: error: passing 'char[4]' to parameter of incompatible type 'struct A'
ptrrec2.c:3: error: passing 'struct A *' to parameter of incompatible type 'struct A'; remove &
ptrrec3.c:3: error: returning 'const char *' from a function with incompatible result type 'struct A'"
check "a floating value where a pointer is needed, and a pointer where a floating value is, are refused by name at the line (0.288): an argument each way and a cast each way, the casts in clang's words (1.6.14), the arguments too (1.6.26)" "$(n=0; for body in 'static void f(double d) { usep(d); }' 'static void f(char *q) { used(q); }' 'static double f(char *q) { return (double)q; }' 'static void f(double d) { usep((char *)d); }'; do n=$((n + 1)); printf 'static void usep(const char *p) { (void)p; }\nstatic void used(double d) { (void)d; }\n%s\nint main(void) { return 0; }\n' "$body" > fpp$n.c; "$CICILI" -fsyntax-only fpp$n.c 2>&1 | head -1; done)" "fpp1.c:3: error: passing 'double' to parameter of incompatible type 'const char *'
fpp2.c:3: error: passing 'char *' to parameter of incompatible type 'double'
fpp3.c:3: error: pointer cannot be cast to type 'double'
fpp4.c:3: error: operand of type 'double' cannot be cast to a pointer type"
check "C's sites of a value of no conversion, in clang's words (1.6.26; C17 6.5.16.1/1, 6.5.2.2/2, 6.8.6.4/3): the value's typedef as written with its (aka ...), a parameter's typedef, an assignment and an initializer of a typedef's value, a result and an initializer of a struct with no tag, and a pointer and a floating value each way at a return, an assignment and an initializer, an array by its array's type, and a record returned by memory" "$(n=0; for src in 'struct A { long w[1]; };\ntypedef int I;\nstatic long use(struct A a) { return a.w[0]; }\nstatic long f(I x) { return use(x); }\nint main(void) { return 0; }' 'struct A { long w[1]; };\nstruct B { long w[1]; };\ntypedef struct A TA;\nstatic long use(TA a) { return a.w[0]; }\nstatic long f(struct B b) { return use(b); }\nint main(void) { return 0; }' 'struct A { long w[1]; };\ntypedef int I;\nint main(void) { struct A a; I x = 1; a = x; return 0; }' 'struct A { long w[1]; };\ntypedef struct { int k; } V;\nstatic struct A g(V v) { return v; }\nint main(void) { return 0; }' 'struct A { long w[1]; };\ntypedef struct { int k; } V;\nint main(void) { V v = {1}; struct A a = v; return 0; }' 'static double f(char *q) { return q; }\nint main(void) { return 0; }' 'static void f(char *q) { double d; d = q; (void)d; }\nint main(void) { return 0; }' 'static void f(double d) { char *p = d; (void)p; }\nint main(void) { return 0; }' 'struct A { long w[1]; };\nstatic long use(struct A a) { return a.w[0]; }\nstatic long f(void) { char b[4] = "abc"; return use(b); }\nint main(void) { return 0; }' 'struct A { long w[4]; };\nstruct B { long w[4]; };\nstatic struct A f(struct B b) { return b; }\nint main(void) { return 0; }'; do n=$((n + 1)); printf "$src\n" > site$n.c; "$CICILI" -fsyntax-only site$n.c 2>&1 | head -1; done)" "site1.c:4: error: passing 'I' (aka 'int') to parameter of incompatible type 'struct A'
site2.c:5: error: passing 'struct B' to parameter of incompatible type 'TA' (aka 'struct A')
site3.c:3: error: assigning to 'struct A' from incompatible type 'I' (aka 'int')
site4.c:3: error: returning 'V' from a function with incompatible result type 'struct A'
site5.c:3: error: initializing 'struct A' with an expression of incompatible type 'V'
site6.c:1: error: returning 'char *' from a function with incompatible result type 'double'
site7.c:1: error: assigning to 'double' from incompatible type 'char *'
site8.c:1: error: initializing 'char *' with an expression of incompatible type 'double'
site9.c:3: error: passing 'char[4]' to parameter of incompatible type 'struct A'
site10.c:3: error: returning 'struct B' from a function with incompatible result type 'struct A'"
check "C++: a floating value cast to a pointer, and a pointer cast to a floating type, in clang++'s words by the cast's spelling (1.6.26; [expr.cast]/4, [expr.static.cast], [expr.reinterpret.cast], [expr.const.cast]): a C-style, a static, a reinterpret, a const and a functional cast, through a typedef and an alias, of a float, a long double and a const double" "$(n=0; for src in 'typedef int *IP;\nusing P = int *;\ntypedef double D;\nint main() { double d = 1.0; float f = 1.0f; long double ld = 1.0L; const double cd = 2.0; int x = 0; int *q = &x; (void)((int *)d); return 0; }' 'typedef int *IP;\nusing P = int *;\ntypedef double D;\nint main() { double d = 1.0; float f = 1.0f; long double ld = 1.0L; const double cd = 2.0; int x = 0; int *q = &x; (void)(static_cast<int *>(d)); return 0; }' 'typedef int *IP;\nusing P = int *;\ntypedef double D;\nint main() { double d = 1.0; float f = 1.0f; long double ld = 1.0L; const double cd = 2.0; int x = 0; int *q = &x; (void)(reinterpret_cast<int *>(d)); return 0; }' 'typedef int *IP;\nusing P = int *;\ntypedef double D;\nint main() { double d = 1.0; float f = 1.0f; long double ld = 1.0L; const double cd = 2.0; int x = 0; int *q = &x; (void)(const_cast<int *>(d)); return 0; }' 'typedef int *IP;\nusing P = int *;\ntypedef double D;\nint main() { double d = 1.0; float f = 1.0f; long double ld = 1.0L; const double cd = 2.0; int x = 0; int *q = &x; (void)(P(d)); return 0; }' 'typedef int *IP;\nusing P = int *;\ntypedef double D;\nint main() { double d = 1.0; float f = 1.0f; long double ld = 1.0L; const double cd = 2.0; int x = 0; int *q = &x; (void)(IP(d)); return 0; }' 'typedef int *IP;\nusing P = int *;\ntypedef double D;\nint main() { double d = 1.0; float f = 1.0f; long double ld = 1.0L; const double cd = 2.0; int x = 0; int *q = &x; (void)((IP)d); return 0; }' 'typedef int *IP;\nusing P = int *;\ntypedef double D;\nint main() { double d = 1.0; float f = 1.0f; long double ld = 1.0L; const double cd = 2.0; int x = 0; int *q = &x; (void)((double)q); return 0; }' 'typedef int *IP;\nusing P = int *;\ntypedef double D;\nint main() { double d = 1.0; float f = 1.0f; long double ld = 1.0L; const double cd = 2.0; int x = 0; int *q = &x; (void)(static_cast<double>(q)); return 0; }' 'typedef int *IP;\nusing P = int *;\ntypedef double D;\nint main() { double d = 1.0; float f = 1.0f; long double ld = 1.0L; const double cd = 2.0; int x = 0; int *q = &x; (void)(reinterpret_cast<double>(q)); return 0; }' 'typedef int *IP;\nusing P = int *;\ntypedef double D;\nint main() { double d = 1.0; float f = 1.0f; long double ld = 1.0L; const double cd = 2.0; int x = 0; int *q = &x; (void)(double(q)); return 0; }' 'typedef int *IP;\nusing P = int *;\ntypedef double D;\nint main() { double d = 1.0; float f = 1.0f; long double ld = 1.0L; const double cd = 2.0; int x = 0; int *q = &x; (void)(D(q)); return 0; }' 'typedef int *IP;\nusing P = int *;\ntypedef double D;\nint main() { double d = 1.0; float f = 1.0f; long double ld = 1.0L; const double cd = 2.0; int x = 0; int *q = &x; (void)((float)q); return 0; }' 'typedef int *IP;\nusing P = int *;\ntypedef double D;\nint main() { double d = 1.0; float f = 1.0f; long double ld = 1.0L; const double cd = 2.0; int x = 0; int *q = &x; (void)((int *)ld); return 0; }' 'typedef int *IP;\nusing P = int *;\ntypedef double D;\nint main() { double d = 1.0; float f = 1.0f; long double ld = 1.0L; const double cd = 2.0; int x = 0; int *q = &x; (void)((int *)cd); return 0; }' 'typedef int *IP;\nusing P = int *;\ntypedef double D;\nint main() { double d = 1.0; float f = 1.0f; long double ld = 1.0L; const double cd = 2.0; int x = 0; int *q = &x; (void)((void *)d); return 0; }'; do n=$((n + 1)); printf "$src\n" > fpcast$n.cpp; "$ROOT/bin/cicilang++" -c fpcast$n.cpp -o fpcast$n.o 2>&1 | head -1; done)" "fpcast1.cpp:4: error: cannot cast from type 'double' to pointer type 'int *'
fpcast2.cpp:4: error: cannot cast from type 'double' to pointer type 'int *'
fpcast3.cpp:4: error: reinterpret_cast from 'double' to 'int *' is not allowed
fpcast4.cpp:4: error: const_cast from 'double' to 'int *' is not allowed
fpcast5.cpp:4: error: cannot cast from type 'double' to pointer type 'P' (aka 'int *')
fpcast6.cpp:4: error: cannot cast from type 'double' to pointer type 'IP' (aka 'int *')
fpcast7.cpp:4: error: cannot cast from type 'double' to pointer type 'IP' (aka 'int *')
fpcast8.cpp:4: error: C-style cast from 'int *' to 'double' is not allowed
fpcast9.cpp:4: error: static_cast from 'int *' to 'double' is not allowed
fpcast10.cpp:4: error: reinterpret_cast from 'int *' to 'double' is not allowed
fpcast11.cpp:4: error: functional-style cast from 'int *' to 'double' is not allowed
fpcast12.cpp:4: error: functional-style cast from 'int *' to 'D' (aka 'double') is not allowed
fpcast13.cpp:4: error: C-style cast from 'int *' to 'float' is not allowed
fpcast14.cpp:4: error: cannot cast from type 'long double' to pointer type 'int *'
fpcast15.cpp:4: error: cannot cast from type 'double' to pointer type 'int *'
fpcast16.cpp:4: error: cannot cast from type 'double' to pointer type 'void *'"
# THE AMBITIOUS PROGRAM'S FINDINGS 33 AND 34 (0.302): an initializer that gives more than its object holds, a call of another count
# of arguments than its prototype's, an integer and a pointer converted as if by assignment -- each refused in clang's words at its
# line; and the command's verdict, which an error that cocolog reports past the inputs took for a success
check "an initializer that gives more than its object holds is said in clang's words at its line (0.302), a warning in C (1.6.104): an element past an array's bound, here and at file scope (finding 33: the count went below zero and the stack was gone), a designator past the bound and below zero, a member past a struct's last, a union's second, a scalar's second value, a literal longer than its array, here and at file scope" "$(n=0; for body in 'int main(void) { int a[2] = {1, 2, 3}; return a[1]; }' 'static const struct { const char *n; int v; } defs[2] = { {"a", 0}, {"b", 1}, {"c", 0} }; int main(void) { return defs[1].v; }' 'int main(void) { int a[2] = {[5] = 1}; return a[0]; }' 'static int g[2] = {[-1] = 1}; int main(void) { return g[0]; }' 'struct p { int a; }; int main(void) { struct p s = {1, 2}; return s.a; }' 'union u { int a; float b; }; static union u g = {1, 2}; int main(void) { return g.a; }' 'int main(void) { int x = {1, 2}; return x; }' 'int main(void) { char s[2] = "abc"; return s[0]; }' 'static char g[2] = "abc"; int main(void) { return g[0]; }'; do n=$((n + 1)); printf '%s\n' "$body" > init$n.c; "$CICILI" -fsyntax-only init$n.c 2>&1 | head -1; done)" "init1.c:1: warning: excess elements in array initializer [-Wexcess-initializers]
init2.c:1: warning: excess elements in array initializer [-Wexcess-initializers]
init3.c:1: error: array designator index (5) exceeds array bounds (2)
init4.c:1: error: array designator value '-1' is negative
init5.c:1: warning: excess elements in struct initializer [-Wexcess-initializers]
init6.c:1: warning: excess elements in union initializer [-Wexcess-initializers]
init7.c:1: warning: excess elements in scalar initializer [-Wexcess-initializers]
init8.c:1: warning: initializer-string for char array is too long [-Wexcess-initializers]
init9.c:1: warning: initializer-string for char array is too long [-Wexcess-initializers]"
check "... and in C++, where a literal's terminator counts (0.302)" "$(n=0; for body in 'int main() { char s[3] = "abc"; return s[0]; }' 'int main() { int a[2] = {1, 2, 3}; return a[0]; }'; do n=$((n + 1)); printf '%s\n' "$body" > initpp$n.cpp; "$ROOT/bin/cicilang++" -c initpp$n.cpp -o initpp$n.o 2>&1 | head -1; done)" "initpp1.cpp:1: error: initializer-string for char array is too long, array size is 3 but initializer has size 4 (including the null terminating character)
initpp2.cpp:1: error: excess elements in array initializer"
# A TABLE LONGER THAN ITS BOUND (0.310; the Ambitious program's finding over its CSS table, the kin of finding 33): its rows put in
# place by an #include inside the table, under an X-macro's #define there; its bound an earlier declaration's, which an array
# of no bound takes (C17 6.2.7/3); and a global's refusal after a function's definition, which named the function's line --
# each refused at the table's line, in clang's words
printf 'R("a", 0)\nR("b", 1)\nR("c", 2)\n' > tabrows.def
check "a table longer than its bound is said at its line, a warning in C (1.6.104): its rows an #include's, its bound an earlier declaration's, after a function's definition (0.310)" "$(n=0; for body in '#define R(n, i) {n, i},\nstatic const struct { const char *n; int v; } t[2] = {\n#include "tabrows.def"\n};\nint main(void) { return t[1].v; }' 'extern int t[2];\nint t[] = {1, 2, 3};\nint main(void) { return t[1]; }' 'static int f(void) { return 1; }\nstatic int t[1] = {1, 2};\nint main(void) { return t[0] + f(); }'; do n=$((n + 1)); printf '%b\n' "$body" > tab$n.c; "$CICILI" -fsyntax-only tab$n.c 2>&1 | head -1; done)" "tab1.c:2: warning: excess elements in array initializer [-Wexcess-initializers]
tab2.c:2: warning: excess elements in array initializer [-Wexcess-initializers]
tab3.c:2: warning: excess elements in array initializer [-Wexcess-initializers]"
check "a call of another count of arguments than its prototype's is refused in clang's words at its line (0.302): too many, too few (finding 34), an ellipsis's named parameters, a parameter named, through a pointer, (void), a K&R definition's own words, a prototype kept by a later () declaration" "$(n=0; for body in 'static int f(int a, int b) { return a + b; } int main(void) { return f(1, 2, 3); }' 'int pick(const char *family, int bold, int italic); int main(void) { return pick("serif", 1); }' 'int printf(const char *fmt, ...); int main(void) { return printf(); }' 'static int one(int n) { return n; } int main(void) { return one(); }' 'static int one(int n) { return n; } int main(void) { return one(1, 2); }' 'static int g(int a, int b) { return a + b; } int main(void) { int (*p)(int, int) = g; return p(1); }' 'static int v(void) { return 0; } int main(void) { return v(1); }' 'int add(a, b) int a; int b; { return a + b; } int main(void) { return add(1); }' 'int f(int a, int b); int f(); int main(void) { return f(1); }' 'static int s(int a, int b, ...) { return a + b; } int main(void) { return s(1); }'; do n=$((n + 1)); printf '%s\n' "$body" > callc$n.c; "$CICILI" -std=c17 -fsyntax-only callc$n.c 2>&1 | head -1; done)" "callc1.c:1: error: too many arguments to function call, expected 2, have 3
callc2.c:1: error: too few arguments to function call, expected 3, have 2
callc3.c:1: error: too few arguments to function call, at least argument 'fmt' must be specified
callc4.c:1: error: too few arguments to function call, single argument 'n' was not specified
callc5.c:1: error: too many arguments to function call, expected single argument 'n', have 2 arguments
callc6.c:1: error: too few arguments to function call, expected 2, have 1
callc7.c:1: error: too many arguments to function call, expected 0, have 1
callc8.c:1: error: too few arguments in call to 'add'
callc9.c:1: error: too few arguments to function call, expected 2, have 1
callc10.c:1: error: too few arguments to function call, expected at least 2, have 1"
check "an integer and a pointer converted as if by assignment are refused in clang's words at the line (0.302): an argument each way, an initializer, an assignment, a result each way, an enum parameter, clang's hint and flag (1.6.77)" "$(n=0; for body in 'static int f(int a) { return a; } int main(void) { char *p = "x"; return f(p); }' 'static int g(char *p) { return p == 0; } int main(void) { return g(5); }' 'int main(void) { const char *p = "x"; int x = p; return x == 0; }' 'int main(void) { char *p = "x"; long x; x = p; return x == 0; }' 'static int r(char *p) { return p; } int main(void) { return r("x") == 0; }' 'static char *r(void) { return 5; } int main(void) { return r() == 0; }' 'enum e { A }; static int h(enum e v) { return v; } int main(void) { char *p = "x"; return h(p); }'; do n=$((n + 1)); printf '%s\n' "$body" > intptr$n.c; "$CICILI" -fsyntax-only intptr$n.c 2>&1 | head -1; done)" "intptr1.c:1: error: incompatible pointer to integer conversion passing 'char *' to parameter of type 'int' [-Wint-conversion]
intptr2.c:1: error: incompatible integer to pointer conversion passing 'int' to parameter of type 'char *' [-Wint-conversion]
intptr3.c:1: error: incompatible pointer to integer conversion initializing 'int' with an expression of type 'const char *' [-Wint-conversion]
intptr4.c:1: error: incompatible pointer to integer conversion assigning to 'long' from 'char *' [-Wint-conversion]
intptr5.c:1: error: incompatible pointer to integer conversion returning 'char *' from a function with result type 'int' [-Wint-conversion]
intptr6.c:1: error: incompatible integer to pointer conversion returning 'int' from a function with result type 'char *' [-Wint-conversion]
intptr7.c:1: error: incompatible pointer to integer conversion passing 'char *' to parameter of type 'enum e' [-Wint-conversion]"
check "... and in C++, a call that no overload fits by its count or by an integer and a pointer, in clang++'s words, a struct for an int as the overloads' words too (1.6.28), and a call through a pointer of another count (0.302)" "$(n=0; for body in 'static int f(int a, int b) { return a + b; } int main() { return f(1, 2, 3); }' 'static int g(char *p) { return p == 0; } int main() { return g(5); }' 'static int f(int a, int b = 2) { return a * b; } int main() { return f(); }' 'static int f(int a, int b) { return a + b; } int main() { int (*g)(int, int) = f; return g(1); }' 'struct S { int (*op)(int); }; static int one(int a) { return a; } int main() { S s = {one}; return s.op(1, 2); }' 'static int f(int a, int b) { return a + b; } static int f(char *p) { return p != 0; } int main() { return f(5); }' 'static long f(long v) { return v; } int main() { int x = 3; return (int)f(&x); }' 'struct S { int a; }; static int f(int v) { return v; } int main() { S s = {1}; return f(s); }'; do n=$((n + 1)); printf '%s\n' "$body" > callpp$n.cpp; "$ROOT/bin/cicilang++" -c callpp$n.cpp -o callpp$n.o 2>&1 | head -1; done)" "callpp1.cpp:1: error: no matching function for call to 'f'
callpp2.cpp:1: error: no matching function for call to 'g'
callpp3.cpp:1: error: no matching function for call to 'f'
callpp4.cpp:1: error: too few arguments to function call, expected 2, have 1
callpp5.cpp:1: error: too many arguments to function call, expected 1, have 2
callpp6.cpp:1: error: no matching function for call to 'f'
callpp7.cpp:1: error: no matching function for call to 'f'
callpp8.cpp:1: error: no matching function for call to 'f'"
check "C++: a call whose argument fits no candidate by its type is the overloads' words (1.6.28; [conv], [over.best.ics]): a plain struct for a scalar, a floating value and a pointer for each other, a pointer to another type, an integer and another enumeration for an enumeration -- two of them built and read the wrong bits, and the rest had the lowering's words -- after what fits and builds, first: a base's pointer, a void pointer, an added const, a class's conversion" "$(n=0; for src in 'enum E { A, B };
static int f(E e) { return e; }
int main() { return f(B) - 1; }' 'static int g(int v) { return v; }
static int f(int (*p)(int)) { return p(1); }
int main() { return f(g) - 1; }' 'template <class T> struct W { T v; };
static int f(W<int> *p) { return p->v; }
int main() { W<int> w = {0}; return f(&w); }' 'struct B {}; struct D : B {};
static int f(B *p) { return p != 0; }
int main() { D d; return f(&d); }' 'static int f(void *p) { return p != 0; }
int main() { int x = 0; return f(&x); }' 'static int f(int *p) { return p != 0; }
int main() { void *v = 0; return f((int *)v) + f(static_cast<int *>(v)); }' 'static int f(const int *p) { return p != 0; }
int main() { int x = 0; return f(&x); }' 'struct S { operator int() const { return 3; } };
static int f(int v) { return v; }
int main() { S s; return f(s); }' 'struct S { int a; };
static int f(int v) { return v; }
int main() { S s = {1}; return f(s); }' 'static int f(int *p) { return p != 0; }
int main() { char c[4] = {0}; return f(c); }' 'static int f(const char *p) { return p != 0; }
int main() { double d = 1; return f(d); }' 'static double f(double v) { return v; }
int main() { int x = 0; return (int)f(&x); }' 'static int f(long *p) { return p != 0; }
int main() { int x = 0; return f(&x); }' 'enum E { A };
static int f(E e) { return e; }
int main() { return f(1); }' 'enum E { A }; enum F { B };
static int f(E e) { return e; }
int main() { return f(B); }'; do n=$((n + 1)); printf "$src\n" > misfit$n.cpp; "$ROOT/bin/cicilang++" -c misfit$n.cpp -o misfit$n.o 2>&1 | head -1; done)" "misfit9.cpp:3: error: no matching function for call to 'f'
misfit10.cpp:2: error: no matching function for call to 'f'
misfit11.cpp:2: error: no matching function for call to 'f'
misfit12.cpp:2: error: no matching function for call to 'f'
misfit13.cpp:2: error: no matching function for call to 'f'
misfit14.cpp:3: error: no matching function for call to 'f'
misfit15.cpp:3: error: no matching function for call to 'f'"
check "C++: a pointer to another type and a floating value for a pointer, at an initializer, an assignment and a return, in clang++'s words (1.6.28; [conv.ptr]): each built, but the floating value, the lowering's no conversion -- after what C++ takes, first: a base's pointer, a void pointer, an added const, a cast" "$(n=0; for src in 'struct B {}; struct D : B {};
int main() { D d; B *b = &d; void *v = b; const B *cb = b; return v != cb; }' 'int main() { int x = 0; long *p = (long *)&x; return p != 0; }' 'int main() { char c[4] = {0}; int *p = c; return p != 0; }' 'int main() { char c[4] = {0}; char *q = c; int *p = 0; p = q; return p != 0; }' 'static int *f(char *q) { return q; }
int main() { return f(0) != 0; }' 'int main() { double d = 1; int *p = &d; return *p; }' 'int main() { int *p = 0; double d = 2; p = d; return 0; }'; do n=$((n + 1)); printf "$src\n" > ptrsite$n.cpp; "$ROOT/bin/cicilang++" -c ptrsite$n.cpp -o ptrsite$n.o 2>&1 | head -1; done)" "ptrsite3.cpp:1: error: cannot initialize a variable of type 'int *' with an lvalue of type 'char[4]'
ptrsite4.cpp:1: error: incompatible pointer types assigning to 'int *' from 'char *'
ptrsite5.cpp:1: error: cannot initialize return object of type 'int *' with an lvalue of type 'char *'
ptrsite6.cpp:1: error: cannot initialize a variable of type 'int *' with an rvalue of type 'double *'
ptrsite7.cpp:1: error: assigning to 'int *' from incompatible type 'double'"
check "C++: a qualified call of one function with another count, in clang++'s words by its count, its defaults and its ellipsis (1.6.26): a C function through std:: and ::, a namespace's, one a using names, a static member's -- each was the overloads' no matching function --, an overload set and a bare name as the overloads', a template's misfit by name, and a pointer's count alone" "$(n=0; for src in '#include <cstdio>\nint main() { return std::printf(); }' '#include <cstdio>\nint main() { return std::puts(); }' '#include <cstdio>\nint main() { return std::puts("a", "b"); }' '#include <cstring>\nint main() { return (int)std::strcmp("a"); }' 'namespace n { void f(int); }\nint main() { n::f(); }' 'extern "C" void f(int);\nnamespace n { using ::f; }\nint main() { n::f(); }' 'void f(int a);\nint main() { ::f(); }' 'namespace n { void f(int a, int b); }\nint main() { n::f(1); }' 'namespace n { void f(int a, ...); }\nint main() { n::f(); }' 'namespace n { void f(int a, int b = 2); }\nint main() { n::f(); }' 'namespace n { void f(int a, int b = 2); }\nint main() { n::f(1, 2, 3); }' 'namespace n { void f(int a = 1); }\nint main() { n::f(1, 2); }' 'namespace n { void f(int, int = 2); }\nint main() { n::f(); }' 'namespace n { void f(); }\nint main() { n::f(1); }' 'namespace n { void f(int a); }\nint main() { n::f(1, 2); }' 'namespace n { void f(int a, int b, ...); }\nint main() { n::f(1); }' 'namespace n { void f(int a); void f(double); }\nint main() { n::f(); }' 'void f(int);\nint main() { f(); }' 'namespace n { template <class T> void f(T); }\nint main() { n::f(); }' 'struct S { static int g(int a, int b = 1); };\nint main() { return S::g(); }' 'struct S { static int g(int a, ...); };\nint main() { return S::g(); }' 'struct S { static int g(int a); static int g(double); };\nint main() { return S::g(); }' 'struct S { static int g(int a, int b = 1, int c = 2); };\nint main() { return S::g(1, 2, 3, 4); }' 'static int h(int a, int b) { return a + b; }\nint main() { int (*p)(int, int) = h; return p(1); }'; do n=$((n + 1)); printf "$src\n" > qcount$n.cpp; "$ROOT/bin/cicilang++" -c qcount$n.cpp -o qcount$n.o 2>&1 | head -1; done)" "qcount1.cpp:2: error: too few arguments to function call, at least argument '__format' must be specified
qcount2.cpp:2: error: too few arguments to function call, single argument '__s' was not specified
qcount3.cpp:2: error: too many arguments to function call, expected single argument '__s', have 2 arguments
qcount4.cpp:2: error: too few arguments to function call, expected 2, have 1
qcount5.cpp:2: error: too few arguments to function call, expected 1, have 0
qcount6.cpp:3: error: too few arguments to function call, expected 1, have 0
qcount7.cpp:2: error: too few arguments to function call, single argument 'a' was not specified
qcount8.cpp:2: error: too few arguments to function call, expected 2, have 1
qcount9.cpp:2: error: too few arguments to function call, at least argument 'a' must be specified
qcount10.cpp:2: error: too few arguments to function call, at least argument 'a' must be specified
qcount11.cpp:2: error: too many arguments to function call, expected at most 2, have 3
qcount12.cpp:2: error: too many arguments to function call, expected at most single argument 'a', have 2 arguments
qcount13.cpp:2: error: too few arguments to function call, expected at least 1, have 0
qcount14.cpp:2: error: too many arguments to function call, expected 0, have 1
qcount15.cpp:2: error: too many arguments to function call, expected single argument 'a', have 2 arguments
qcount16.cpp:2: error: too few arguments to function call, expected at least 2, have 1
qcount17.cpp:2: error: no matching function for call to 'f'
qcount18.cpp:2: error: no matching function for call to 'f'
qcount19.cpp:2: error: no matching function for call to 'f'
qcount20.cpp:2: error: too few arguments to function call, at least argument 'a' must be specified
qcount21.cpp:2: error: too few arguments to function call, at least argument 'a' must be specified
qcount22.cpp:2: error: no matching function for call to 'g'
qcount23.cpp:2: error: too many arguments to function call, expected at most 3, have 4
qcount24.cpp:2: error: too few arguments to function call, expected 2, have 1"
check "C++: a member function named with its class that none takes, in clang++'s words (1.6.26): one by its count inside its class and a base's, an overload set as the member set's, and a member that is not static called with no object -- which was called over a null this, or was undeclared('S.m') --, a static member by its defaults and a static set" "$(n=0; for src in 'struct S { int m(int a); int k() { return S::m(); } };\nint main() { return 0; }' 'struct S { int m(int a); int m(double); int k() { return S::m(); } };\nint main() { return 0; }' 'struct S { int m(int a); };\nint main() { return S::m(); }' 'struct S { int m(int a); };\nint main() { return S::m(1); }' 'struct B { int m(int a); }; struct S : B { int k() { return B::m(); } };\nint main() { return 0; }' 'struct S { static int g(int a, int b = 1); };\nint main() { return S::g(); }' 'struct S { static int g(int a); static int g(double); };\nint main() { return S::g(); }'; do n=$((n + 1)); printf "$src\n" > qmember$n.cpp; "$ROOT/bin/cicilang++" -c qmember$n.cpp -o qmember$n.o 2>&1 | head -1; done)" "qmember1.cpp:1: error: too few arguments to function call, single argument 'a' was not specified
qmember2.cpp:1: error: no matching member function for call to 'm'
qmember3.cpp:2: error: call to non-static member function without an object argument
qmember4.cpp:2: error: call to non-static member function without an object argument
qmember5.cpp:1: error: too few arguments to function call, single argument 'a' was not specified
qmember6.cpp:2: error: too few arguments to function call, at least argument 'a' must be specified
qmember7.cpp:2: error: no matching function for call to 'g'"
check "C++: a subscript over a plain struct, in clang++'s words by its left operand (1.6.26): it was named as a binary operator's operands, which 1.6.25's net found in the ccllib gate" "$(n=0; for src in 'struct S { int a; };\nint main() { S s{1}; return s[1]; }' 'struct S { int a; };\nint main() { S s{1}; return 1[s]; }' 'struct S { int a; };\nint main() { S s{1}; int *p = 0; return p[s]; }' 'struct S { int a; };\nstruct T { int b; };\nint main() { S s{1}; T t{2}; return s[t]; }'; do n=$((n + 1)); printf "$src\n" > subrec$n.cpp; "$ROOT/bin/cicilang++" -c subrec$n.cpp -o subrec$n.o 2>&1 | head -1; done)" "subrec1.cpp:2: error: type 'S' does not provide a subscript operator
subrec2.cpp:2: error: type 'int' does not provide a subscript operator
subrec3.cpp:2: error: no viable overloaded operator[] for type 'int *'
subrec4.cpp:3: error: type 'S' does not provide a subscript operator"
check "C++: the operand pairs of a built-in binary operator that no guess of the reader's makes, in clang++'s words (1.6.28; [expr.mul], [expr.add], [expr.shift], [expr.bit.and]): * and / over a pointer, the integer operators over a pointer or a floating value, a pointer and a floating value, an integer less a pointer -- they were type(unknown), LLVM's words or built -- after the pairs that C++ takes, first" "$(n=0; for src in 'int main() { int x = 0; int *p = &x, *q = &x; double d = 1.0; (void)(p - q); return 0; }' 'int main() { int x = 0; int *p = &x, *q = &x; double d = 1.0; (void)(p + 1); return 0; }' 'int main() { int x = 0; int *p = &x, *q = &x; double d = 1.0; (void)(d / 2); return 0; }' 'int main() { int x = 0; int *p = &x, *q = &x; double d = 1.0; (void)(x %% 3); return 0; }' 'int main() { int x = 0; int *p = &x, *q = &x; double d = 1.0; (void)(x * 2.0); return 0; }' 'int main() { int x = 0; int *p = &x, *q = &x; double d = 1.0; (void)(p * 2); return 0; }' 'int main() { int x = 0; int *p = &x, *q = &x; double d = 1.0; (void)(p / 2); return 0; }' 'int main() { int x = 0; int *p = &x, *q = &x; double d = 1.0; (void)(p %% 2); return 0; }' 'int main() { int x = 0; int *p = &x, *q = &x; double d = 1.0; (void)(p & 1); return 0; }' 'int main() { int x = 0; int *p = &x, *q = &x; double d = 1.0; (void)(p | 1); return 0; }' 'int main() { int x = 0; int *p = &x, *q = &x; double d = 1.0; (void)(p ^ 1); return 0; }' 'int main() { int x = 0; int *p = &x, *q = &x; double d = 1.0; (void)(p << 1); return 0; }' 'int main() { int x = 0; int *p = &x, *q = &x; double d = 1.0; (void)(d %% 2); return 0; }' 'int main() { int x = 0; int *p = &x, *q = &x; double d = 1.0; (void)(d & 1); return 0; }' 'int main() { int x = 0; int *p = &x, *q = &x; double d = 1.0; (void)(d << 1); return 0; }' 'int main() { int x = 0; int *p = &x, *q = &x; double d = 1.0; (void)(1 << d); return 0; }' 'int main() { int x = 0; int *p = &x, *q = &x; double d = 1.0; (void)(2 - p); return 0; }' 'int main() { int x = 0; int *p = &x, *q = &x; double d = 1.0; (void)(p + 1.5); return 0; }' 'int main() { int x = 0; int *p = &x, *q = &x; double d = 1.0; (void)(p - 1.5); return 0; }' 'int main() { int x = 0; int *p = &x, *q = &x; double d = 1.0; (void)(1.5 + p); return 0; }' 'int main() { int x = 0; int *p = &x, *q = &x; double d = 1.0; (void)(d >> 1); return 0; }'; do n=$((n + 1)); printf "$src\n" > pairs$n.cpp; "$ROOT/bin/cicilang++" -c pairs$n.cpp -o pairs$n.o 2>&1 | head -1; done)" "pairs6.cpp:1: error: invalid operands to binary expression ('int *' and 'int')
pairs7.cpp:1: error: invalid operands to binary expression ('int *' and 'int')
pairs8.cpp:1: error: invalid operands to binary expression ('int *' and 'int')
pairs9.cpp:1: error: invalid operands to binary expression ('int *' and 'int')
pairs10.cpp:1: error: invalid operands to binary expression ('int *' and 'int')
pairs11.cpp:1: error: invalid operands to binary expression ('int *' and 'int')
pairs12.cpp:1: error: invalid operands to binary expression ('int *' and 'int')
pairs13.cpp:1: error: invalid operands to binary expression ('double' and 'int')
pairs14.cpp:1: error: invalid operands to binary expression ('double' and 'int')
pairs15.cpp:1: error: invalid operands to binary expression ('double' and 'int')
pairs16.cpp:1: error: invalid operands to binary expression ('int' and 'double')
pairs17.cpp:1: error: invalid operands to binary expression ('int' and 'int *')
pairs18.cpp:1: error: invalid operands to binary expression ('int *' and 'double')
pairs19.cpp:1: error: invalid operands to binary expression ('int *' and 'double')
pairs20.cpp:1: error: invalid operands to binary expression ('double' and 'int *')
pairs21.cpp:1: error: invalid operands to binary expression ('double' and 'int')"
check "C++: a const place that a call gives, assigned, in clang++'s words by the function's name (1.6.28; [expr.ass]/1): a span of const elements, an operator[] and a member that give a const reference, a free function's, a compound assignment -- C's read-only words -- after a place that is not const, first" "$(n=0; for src in 'struct V { int &operator[](int i) { static int x = 0; return x; } };
int main() { V v; v[0] = 7; return v[0] - 7; }' '#include <span>
int main() { int a[2] = {1, 2}; std::span<const int> c(a); c[0] = 7; return c[0]; }' 'struct V { const int &operator[](int i) const { static int x = 0; return x; } };
int main() { V v; v[0] = 7; return 0; }' 'struct V { const int &at(int i) const { static int x = 0; return x; } };
int main() { V v; v.at(0) = 7; return 0; }' 'static const int &g() { static int x = 0; return x; }
int main() { g() = 3; return 0; }' 'struct V { const int &at(int i) const { static int x = 0; return x; } };
int main() { V v; v.at(0) += 7; return 0; }' 'struct V { const int &at(int i) const { static int x = 0; return x; } };
int main() { V v; V *p = &v; p->at(0) = 7; return 0; }'; do n=$((n + 1)); printf "$src\n" > constret$n.cpp; "$ROOT/bin/cicilang++" -std=c++20 -c constret$n.cpp -o constret$n.o 2>&1 | head -1; done)" "constret2.cpp:2: error: cannot assign to return value because function 'operator[]' returns a const value
constret3.cpp:2: error: cannot assign to return value because function 'operator[]' returns a const value
constret4.cpp:2: error: cannot assign to return value because function 'at' returns a const value
constret5.cpp:2: error: cannot assign to return value because function 'g' returns a const value
constret6.cpp:2: error: cannot assign to return value because function 'at' returns a const value
constret7.cpp:2: error: cannot assign to return value because function 'at' returns a const value"
check "C++: what 1.6.27's broken copies of its rules needed, in clang++'s words (1.6.28): an enumerator named as an argument, through a using of its namespace and to a template, and a function of an anonymous namespace named with its enclosing one and with :: -- which a name that nothing declares took without the guard of an enumerator and of a namespace's key --, then a percent sign written twice before a conversion, and a set with a member template that a plain member's count fits" "$(n=0; for src in 'namespace n { enum C { red = 3 }; }
static int f(int v) { return v; }
int main() { using namespace n; return f(red) - 3; }' 'template <class T> int g(T v) { return (int)v; }
enum C { red = 3 };
int main() { return g(red) - 3; }' 'namespace app { namespace { int hidden(int x) { return x; } } }
int main() { return app::hidden(1) - 1; }' 'namespace { int g(int x) { return x; } }
int main() { return ::g(1) - 1; }' '#include <cstdio>
static void v() {}
int main() { printf("%%%%d %%s", v()); return 0; }' 'struct S { static int m(int v) { return v; } template <class T> static int m(T a, T b) { return 0; } };
int main() { return S::m("x"); }' 'struct S { int m(int v) { return v; } template <class T> int m(T a, T b) { return 0; } int k() { return S::m("x"); } };
int main() { S s; return s.k(); }'; do n=$((n + 1)); printf "$src\n" > needs8$n.cpp; "$ROOT/bin/cicilang++" -std=c++20 -c needs8$n.cpp -o needs8$n.o 2>&1 | head -1; done)" "needs85.cpp:3: error: cannot pass expression of type 'void' to variadic function; expected type from format string was 'char *'
needs86.cpp:2: error: no matching function for call to 'm'
needs87.cpp:1: error: no matching member function for call to 'm'"
check "C++: a static member function's body names no this, no member that is not static and calls no member function that is not static, in clang++'s words (1.6.28; [class.static.mfct]/2, [expr.prim.this]/3, [expr.prim.id.general]/4): bare, named with its class or a base, defined out of its class, a member object and a pointer member called, a template's -- each built, the call with a null this -- after what C++ takes, first: an object's member, a static member, an unevaluated operand, a lambda's and a local class's own members, a pointer to member, a base's static member, an empty one's too" "$(n=0; for src in 'struct S { int m(int v) { return v; } static int k(S &s) { return s.m(1); } static int j() { S s; return S::k(s); } };
int main() { return S::j() - 1; }' 'struct S { static int n(int v) { return v; } static int k() { return S::n(1) + n(0); } };
int main() { return S::k() - 1; }' 'struct S { int m(int v) { return v; } int k() { return S::m(1); } };
int main() { S s; return s.k() - 1; }' 'struct S { int a = 1; static int k() { return sizeof(a); } };
int main() { return S::k() - 4; }' 'struct S { static int n; static int k() { return n + S::n; } };
int S::n = 1;
int main() { return S::k() - 2; }' 'struct S { int a = 1; static int k() { auto l = [](S &s) { return s.a; }; S s; return l(s); } };
int main() { return S::k() - 1; }' 'struct S { int a = 1; static int k() { struct L { int b = 2; int g() { return b + this->b; } }; L l; return l.g(); } };
int main() { return S::k() - 4; }' 'struct S { int a = 1; static int k() { return decltype(a)(1); } };
int main() { return S::k() - 1; }' 'struct S { int a = 1; static int k() { S s; return s.a + sizeof(S::a); } };
int main() { return S::k() - 5; }' 'template <class T> struct W { T a{}; int m() { return 1; } static int k() { W w; return w.m(); } };
int main() { return W<int>::k() - 1; }' 'struct S { int m() { return 1; } static int k() { return (&S::m != nullptr) ? 1 : 0; } };
int main() { return S::k() - 1; }' 'struct B { static int m(int v) { return v; } };
struct S : B { static int k() { return S::m(1) + m(1) + B::m(1); } };
int main() { return S::k() - 3; }' 'struct E { static int m(int v) { return v; } };
template <class C> struct H : protected E { static int k(C c) { return m((int)c); } };
int main() { return H<char>::k(1) - 1; }' 'struct S { int m(int v) { return v; } static int k() { return S::m(1); } };
int main() { return S::k() - 1; }' 'struct S { int m(int v) { return v; } static int k() { return m(1); } };
int main() { return S::k() - 1; }' 'struct S { int a = 1; static int k() { return a; } };
int main() { return S::k() - 1; }' 'struct S { int a = 1; static int k() { return S::a; } };
int main() { return S::k() - 1; }' 'struct S { int a = 1; static int k() { return this->a; } };
int main() { return S::k() - 1; }' 'struct B { int m(int v) { return v; } };
struct S : B { static int k() { return B::m(1); } };
int main() { return S::k() - 1; }' 'struct S { int m(int v) { return v; } static int k(); };
int S::k() { return m(1); }
int main() { return S::k() - 1; }' 'struct S { struct F { int operator()(int v) const { return v; } } f; static int k() { return f(1); } };
int main() { return S::k() - 1; }' 'template <class T> struct W { T a; static int k() { return a; } };
int main() { return W<int>::k(); }' 'struct S { virtual int m() { return 1; } static int k() { return m(); } };
int main() { return S::k() - 1; }' 'struct S { int (*p)(int) = nullptr; static int k() { return p(1); } };
int main() { return S::k(); }' 'struct B { int m(int v) { return v; } };
struct S : B { static int k() { return S::m(1); } };
int main() { return S::k() - 1; }'; do n=$((n + 1)); printf "$src\n" > statics$n.cpp; "$ROOT/bin/cicilang++" -std=c++20 -c statics$n.cpp -o statics$n.o 2>&1 | head -1; done)" "statics14.cpp:1: error: call to non-static member function without an object argument
statics15.cpp:1: error: call to non-static member function without an object argument
statics16.cpp:1: error: invalid use of member 'a' in static member function
statics17.cpp:1: error: invalid use of member 'a' in static member function
statics18.cpp:1: error: invalid use of 'this' outside of a non-static member function
statics19.cpp:2: error: call to non-static member function without an object argument
statics20.cpp:2: error: call to non-static member function without an object argument
statics21.cpp:1: error: invalid use of member 'f' in static member function
statics22.cpp:1: error: invalid use of member 'a' in static member function
statics23.cpp:1: error: call to non-static member function without an object argument
statics24.cpp:1: error: invalid use of member 'p' in static member function
statics25.cpp:2: error: call to non-static member function without an object argument"
check "C++: a lambda that captured no this, made in a member function, names no member of the class that is not static and calls none, in clang++'s words (1.6.29; [expr.prim.lambda.capture]/8): bare, with its class or a base, by this, and in a static member function's lambda the static function's words -- they were an undeclared name, a call with no object and the lowering's words -- after what C++ takes, first: a captured this by name, by reference and by copy, a static member, a parameter and a local of the name, an object handed in, an init-capture" "$(n=0; for src in 'struct S { int a = 1; int m() { return 1; } int k() { auto l = [this] { return m() + a + this->a + S::m(); }; return l(); } };
int main() { S s; return s.k() - 4; }' 'struct S { int a = 1; int m() { return 1; } int k() { auto l = [&] { return m() + a; }; return l(); } };
int main() { S s; return s.k() - 2; }' 'struct S { int a = 1; int m() { return 1; } int k() { auto l = [=] { return m() + a; }; return l(); } };
int main() { S s; return s.k() - 2; }' 'struct S { static int n() { return 1; } int k() { auto l = [] { return n() + S::n(); }; return l(); } };
int main() { S s; return s.k() - 2; }' 'struct S { int a = 1; int k() { auto l = [](int a) { return a; }; return l(2); } };
int main() { S s; return s.k() - 2; }' 'struct S { int a = 1; int k() { auto l = [] { int a = 3; return a; }; return l(); } };
int main() { S s; return s.k() - 3; }' 'struct S { int a = 1; int k() { auto l = [](S &s) { return s.a; }; return l(*this); } };
int main() { S s; return s.k() - 1; }' 'struct S { int a = 1; int k() { auto l = [x = a] { return x; }; return l(); } };
int main() { S s; return s.k() - 1; }' 'struct S { int m() { return 1; } int k() { auto l = [] { return m(); }; return l(); } };
int main() { S s; return s.k() - 1; }' 'struct S { int a = 1; int k() { auto l = [] { return a; }; return l(); } };
int main() { S s; return s.k() - 1; }' 'struct S { int m() { return 1; } int k() { auto l = [] { return S::m(); }; return l(); } };
int main() { S s; return s.k() - 1; }' 'struct S { int a = 1; int k() { auto l = [] { return this->a; }; return l(); } };
int main() { S s; return s.k() - 1; }' 'struct B { int m() { return 1; } };
struct S : B { int k() { auto l = [] { return B::m(); }; return l(); } };
int main() { S s; return s.k() - 1; }' 'struct S { int a = 1; static int k() { auto l = [] { return a; }; return l(); } };
int main() { return S::k() - 1; }' 'struct S { int m() { return 1; } static int k() { auto l = [] { return m(); }; return l(); } };
int main() { return S::k() - 1; }' 'struct S { int a = 1; static int k() { auto l = [] { return this->a; }; return l(); } };
int main() { return S::k() - 1; }'; do n=$((n + 1)); printf "$src\n" > nocap$n.cpp; "$ROOT/bin/cicilang++" -std=c++20 -c nocap$n.cpp -o nocap$n.o 2>&1 | head -1; done)" "nocap9.cpp:1: error: 'this' cannot be implicitly captured in this context
nocap10.cpp:1: error: 'this' cannot be implicitly captured in this context
nocap11.cpp:1: error: 'this' cannot be implicitly captured in this context
nocap12.cpp:1: error: 'this' cannot be implicitly captured in this context
nocap13.cpp:2: error: 'this' cannot be implicitly captured in this context
nocap14.cpp:1: error: invalid use of member 'a' in static member function
nocap15.cpp:1: error: call to non-static member function without an object argument
nocap16.cpp:1: error: invalid use of 'this' outside of a non-static member function"
check "C++: an enumeration given a pointer, and a member initializer of a scalar, in clang++'s words (1.6.29; [conv.ptr]/1, [class.base.init]/7): an assignment, an initializer, a return and a member's -- the enumeration's built, and a member's had an assignment's words -- after what C++ takes, first: an enumerator, a cast, members from their own types, a null pointer constant" "$(n=0; for src in 'enum E { A, B };
int main() { int x = 0; E e = A; e = B; int *p = &x; return e - 1 + (p != 0) - 1; }' 'enum E { A, B };
int main() { E e = (E)1; return e - 1; }' 'struct S { int v; double d; long l; S(int a) : v(a), d(a), l(a) {} };
int main() { S s(2); return s.v - 2; }' 'struct S { int *p; S() : p(0) {} };
int main() { S s; return s.p != 0; }' 'struct S { int *p; S() : p(nullptr) {} };
int main() { S s; return s.p != 0; }' 'enum E { A, B };
int main() { int x = 0; E e = A; e = &x; return 0; }' 'enum E { A, B };
int main() { int x = 0; E e = &x; return 0; }' 'enum class F : int { a };
int main() { int x = 0; F f = &x; return 0; }' 'enum E { A };
int main() { int v[2] = {0, 0}; E e = A; e = v; return 0; }' 'enum E { A, B };
static E f(int *p) { return p; }
int main() { int x = 0; return f(&x); }' 'struct S { int *p; int v; S(int a) : p(a), v(0) {} };
int main() { S s(1); return 0; }' 'struct S { int v; int *q; S(int *a) : v(a), q(0) {} };
int main() { int x; S s(&x); return 0; }' 'struct S { int *p; S(char *q) : p(q) {} };
int main() { char c[4]; S s(c); return 0; }' 'struct S { long v; S(int *q) : v(q) {} };
int main() { int x = 0; S s(&x); return 0; }' 'enum E { A, B };
struct S { E e; S(int *q) : e(q) {} };
int main() { int x = 0; S s(&x); return 0; }'; do n=$((n + 1)); printf "$src\n" > enumptr$n.cpp; "$ROOT/bin/cicilang++" -c enumptr$n.cpp -o enumptr$n.o 2>&1 | head -1; done)" "enumptr6.cpp:2: error: incompatible pointer to integer conversion assigning to 'E' from 'int *'
enumptr7.cpp:2: error: cannot initialize a variable of type 'E' with an rvalue of type 'int *'
enumptr8.cpp:2: error: cannot initialize a variable of type 'F' with an rvalue of type 'int *'
enumptr9.cpp:2: error: assigning to 'E' from incompatible type 'int[2]'
enumptr10.cpp:2: error: cannot initialize return object of type 'E' with an lvalue of type 'int *'
enumptr11.cpp:1: error: cannot initialize a member subobject of type 'int *' with an lvalue of type 'int'
enumptr12.cpp:1: error: cannot initialize a member subobject of type 'int' with an lvalue of type 'int *'
enumptr13.cpp:1: error: cannot initialize a member subobject of type 'int *' with an lvalue of type 'char *'
enumptr14.cpp:1: error: cannot initialize a member subobject of type 'long' with an lvalue of type 'int *'
enumptr15.cpp:2: error: cannot initialize a member subobject of type 'E' with an lvalue of type 'int *'"
check "C++: a const member function writes no member of a base that is not the primary one but a mutable one, in clang++'s words (1.6.29; [dcl.stc]/9, [class.this]/1): bare, through this, of that base's own base, of a virtual base -- a plain one's write built, and a mutable one was found nowhere -- after the mutable ones, first" "$(n=0; for src in 'struct A { int x = 0; virtual ~A() {} };
struct B { mutable int m = 0; int n = 0; };
struct C : A, B { void f() const { m = 1; } };
int main() { C c; c.f(); return c.m - 1; }' 'struct A { int x = 0; };
struct B { mutable int m = 0; int n = 0; };
struct C : A, B { void f() const { m = 2; this->m += 1; } };
int main() { C c; c.f(); return c.m - 3; }' 'struct A { int x = 0; };
struct B { int n = 0; mutable int m = 0; };
struct B2 : B {};
struct C : A, B2 { void f() const { m = 1; } };
int main() { C c; c.f(); return c.m - 1; }' 'struct V { int n = 0; mutable int m = 0; };
struct C : virtual V { void f() const { m = 1; } };
int main() { C c; c.f(); return c.m - 1; }' 'struct A { int x = 0; virtual ~A() {} };
struct B { mutable int m = 0; int n = 0; };
struct C : A, B { void f() const { n = 1; } };
int main() { C c; c.f(); return 0; }' 'struct A { int x = 0; };
struct B { mutable int m = 0; int n = 0; };
struct C : A, B { void f() const { this->n = 1; } };
int main() { C c; c.f(); return 0; }' 'struct A { int x = 0; };
struct B { int n = 0; mutable int m = 0; };
struct B2 : B {};
struct C : A, B2 { void f() const { n = 1; } };
int main() { C c; c.f(); return 0; }' 'struct V { int n = 0; mutable int m = 0; };
struct C : virtual V { void f() const { n = 1; } };
int main() { C c; c.f(); return 0; }'; do n=$((n + 1)); printf "$src\n" > mutbase$n.cpp; "$ROOT/bin/cicilang++" -c mutbase$n.cpp -o mutbase$n.o 2>&1 | head -1; done)" "mutbase5.cpp:3: error: cannot assign to non-static data member within const member function 'f'
mutbase6.cpp:3: error: cannot assign to non-static data member within const member function 'f'
mutbase7.cpp:4: error: cannot assign to non-static data member within const member function 'f'
mutbase8.cpp:2: error: cannot assign to non-static data member within const member function 'f'"
check "C++: a void value of an overloaded function, of a namespace's and of a member's, as an argument, is the overloads' words (1.6.29, which holds 1.6.27's record closed)" "$(n=0; for src in 'static void h(int) {}
static void h(double) {}
static int g(int a) { return a; }
int main() { return g(h(1)); }' 'static void h(int) {}
static void h(double) {}
static int g(int a) { return a; }
static int g(double a) { return 2; }
int main() { return g(h(1.0)); }' 'namespace n { void h(int) {} void h(double) {} }
static int g(int a) { return a; }
int main() { return g(n::h(1)); }' 'struct S { void h(int) {} void h(double) {} };
static int g(int a) { return a; }
int main() { S s; return g(s.h(1)); }'; do n=$((n + 1)); printf "$src\n" > voidov$n.cpp; "$ROOT/bin/cicilang++" -c voidov$n.cpp -o voidov$n.o 2>&1 | head -1; done)" "voidov1.cpp:4: error: no matching function for call to 'g'
voidov2.cpp:5: error: no matching function for call to 'g'
voidov3.cpp:3: error: no matching function for call to 'g'
voidov4.cpp:3: error: no matching function for call to 'g'"
check "C++: a builtin that is only called, named as an auto's initializer, in clang++'s words (1.6.29): it was auto(f) -- after a function's name, first" "$(n=0; for src in 'static void h() {}
int main() { auto f = h; f(); return 0; }' 'int main() { auto f = __builtin_trap; (void)f; return 0; }' 'int main() { auto f = __builtin_unreachable; (void)f; return 0; }' 'int main() { auto f = __builtin_debugtrap; (void)f; return 0; }'; do n=$((n + 1)); printf "$src\n" > bvalue$n.cpp; "$ROOT/bin/cicilang++" -c bvalue$n.cpp -o bvalue$n.o 2>&1 | head -1; done)" "bvalue2.cpp:1: error: builtin functions must be directly called
bvalue3.cpp:1: error: builtin functions must be directly called
bvalue4.cpp:1: error: builtin functions must be directly called"
check "C: a call of a function that GCC's error attribute marks, in clang's words (1.6.29): before and after the declarator, its __error__ spelling -- the attribute was dropped and the call built -- after a warning attribute and the function's name as a value, first" "$(n=0; for src in 'void f(void) __attribute__((warning("x")));
void f(void) {}
int main(void) { f(); return 0; }' 'void f(void) __attribute__((error("x")));
int main(void) { void (*p)(void) = f; (void)p; return 0; }' 'void f(void) __attribute__((error("do not call")));
int main(void) {
  f();
  return 0;
}' '__attribute__((__error__("no"))) int g(int);
int main(void) { return g(1); }' '__attribute__((error("x"))) void f(void);
int main(void) {
  f();
  return 0;
}'; do n=$((n + 1)); printf "$src\n" > errattr$n.c; "$CICILI" -c errattr$n.c -o errattr$n.o 2>&1 | head -1; done)" "errattr3.c:3: error: call to 'f' declared with 'error' attribute: do not call
errattr4.c:2: error: call to 'g' declared with 'error' attribute: no
errattr5.c:3: error: call to 'f' declared with 'error' attribute: x"
check "C++: a void value cast to a decltype type of a name names the type as written, in clang++'s words (1.6.30): a class's and a scalar's -- they named the type it gives -- after the casts of values, first" "$(n=0; for src in 'struct M { int a; };
int main() { M mm{2}; auto x = decltype(mm)(mm); return x.a - 2; }' 'int main() { int k = 0; auto x = decltype(k)(5); return x - 5; }' 'struct M { int a; };
static void f() {}
int main() { M mm{1}; auto x = decltype(mm)(f()); (void)x; return 0; }' 'static void f() {}
int main() { int k = 0; auto x = decltype(k)(f()); (void)x; return 0; }' 'static void f() {}
int main() { double d = 0; auto x = decltype(d)(f()); (void)x; return 0; }'; do n=$((n + 1)); printf "$src\n" > dcast$n.cpp; "$ROOT/bin/cicilang++" -c dcast$n.cpp -o dcast$n.o 2>&1 | head -1; done)" "dcast3.cpp:3: error: no matching conversion for functional-style cast from 'void' to 'decltype(mm)' (aka 'M')
dcast4.cpp:2: error: functional-style cast from 'void' to 'decltype(k)' (aka 'int') is not allowed
dcast5.cpp:2: error: functional-style cast from 'void' to 'decltype(d)' (aka 'double') is not allowed"
check "C: a block's enumerator used after its block is a name that nothing declares, in clang's words (1.6.30; C17 6.2.1/4): in another function, after an inner block, an enum's named one -- each built with its value -- after a block's that shadows the file's and a case's, first" "$(n=0; for src in 'enum { B = 5 };
static int f(void) { enum { A = 1, B = 2 }; return B; }
int main(void) { return B + f() - 7; }' 'static int f(int x) { switch (x) { case 1: { enum { K = 3 }; return K; } } return 0; }
int main(void) { return f(1) - 3; }' 'static int f(void) { enum { A = 1, B = 2 }; return A; }
int main(void) { return B + f() - 3; }' 'static int f(void) { { enum { A = 1, B = 2 }; } return B; }
int main(void) { return f(); }' 'static int f(void) { enum E { A = 1 } e = A; return e; }
int main(void) { return A; }'; do n=$((n + 1)); printf "$src\n" > blkenum$n.c; "$CICILI" -fsyntax-only blkenum$n.c 2>&1 | head -1; done)" "blkenum3.c:2: error: use of undeclared identifier 'B'
blkenum4.c:1: error: use of undeclared identifier 'B'
blkenum5.c:2: error: use of undeclared identifier 'A'"
check "C: a library function that nothing declares, past the forty of 1.6.24, in clang's words and its header's note (1.6.30): math.h's, ctype.h's, stdlib.h's -- they had the words of a function that is no library's -- after a declared one, first" "$(n=0; for src in '#include <math.h>
int main(void) { return (int)log(1.0); }' 'int main(void) { return (int)log(1.0); }' 'int main(void) { return isdigit(48) ? 0 : 1; }' 'int main(void) { return (int)sqrt(4.0) - 2; }' 'int main(void) { return abs(-1) - 1; }' 'int main(void) { return toupper(97) - 65; }' 'int main(void) { return (int)floorf(1.5f) - 1; }' 'int main(void) { exit(0); }'; do n=$((n + 1)); printf "$src\n" > libfn$n.c; "$CICILI" -fsyntax-only libfn$n.c 2>&1 | head -1; done)" "libfn2.c:1: error: call to undeclared library function 'log' with type 'double (double)'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
libfn3.c:1: error: call to undeclared library function 'isdigit' with type 'int (int)'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
libfn4.c:1: error: call to undeclared library function 'sqrt' with type 'double (double)'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
libfn5.c:1: error: call to undeclared library function 'abs' with type 'int (int)'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
libfn6.c:1: error: call to undeclared library function 'toupper' with type 'int (int)'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
libfn7.c:1: error: call to undeclared library function 'floorf' with type 'float (float)'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
libfn8.c:1: error: call to undeclared library function 'exit' with type 'void (int) __attribute__((noreturn))'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]"
check "C++: the address of a compound literal is refused in clang++'s words (1.6.31): a struct's, a scalar's, an array's, a const one's, a typedef's and an alias's with their (aka ...), a struct's written so, an argument's, a union's and an enumeration's -- each built -- after an array's that decays and a member's value, first" "$(n=0; for src in 'struct p { int x, y; };
int main() { int *a = (int[]){ 1, 2 }; return a[0] + ((p){ 1, 2 }).x - 2; }' 'struct p { int x, y; };
int main() { p *q = &(p){ 3, 4 }; return q->x; }' 'int main() { int *e = &(int){ 7 }; return *e; }' 'int main() { int (*a)[2] = &(int[2]){ 1, 2 }; return (*a)[0]; }' 'struct p { int x, y; };
int main() { const p *r = &(const p){ 5, 6 }; return r->y; }' 'struct p { int x, y; };
typedef struct p P;
int main() { P *q = &(P){ 3, 4 }; return q->x; }' 'struct p { int x, y; };
using U = p;
int main() { U *q = &(U){ 3, 4 }; return q->x; }' 'struct p { int x, y; };
int main() { struct p *q = &(struct p){ 3, 4 }; return q->x; }' 'int main() { long *l = &(long){ 9 }; return (int) *l; }' 'struct p { int x, y; };
static int s(const p *a) { return a->x; }
int main() { return s(&(p){ 1, 2 }); }' 'union u { int i; float f; };
int main() { u *q = &(u){ 3 }; return q->i; }' 'enum E { A, B };
int main() { E *e = &(E){ B }; return *e; }' 'struct p { int x, y; };
int main() { const struct p *q = &(const struct p){ 3, 4 }; return q->x; }' 'union u { int i; float f; };
int main() { union u *q = &(union u){ 3 }; return q->i; }'; do n=$((n + 1)); printf "$src\n" > caddr$n.cpp; "$ROOT/bin/cicilang++" -c caddr$n.cpp -o caddr$n.o 2>&1 | head -1; done)" "caddr2.cpp:2: error: taking the address of a temporary object of type 'p'
caddr3.cpp:1: error: cannot take the address of an rvalue of type 'int'
caddr4.cpp:1: error: taking the address of a temporary object of type 'int[2]'
caddr5.cpp:2: error: taking the address of a temporary object of type 'const p'
caddr6.cpp:3: error: taking the address of a temporary object of type 'P' (aka 'struct p')
caddr7.cpp:3: error: taking the address of a temporary object of type 'U' (aka 'p')
caddr8.cpp:2: error: taking the address of a temporary object of type 'struct p'
caddr9.cpp:1: error: cannot take the address of an rvalue of type 'long'
caddr10.cpp:3: error: taking the address of a temporary object of type 'p'
caddr11.cpp:2: error: taking the address of a temporary object of type 'u'
caddr12.cpp:2: error: cannot take the address of an rvalue of type 'E'
caddr13.cpp:2: error: taking the address of a temporary object of type 'const struct p'
caddr14.cpp:2: error: taking the address of a temporary object of type 'union u'"
check "C++: an unevaluated operand of a lambda that captured no this names a member, and this in a static member function's lambda stays refused (1.6.31): sizeof(this->a) there, an evaluated member, a decltype beside an evaluated one -- after sizeof(a) in a static member function's lambda, first" "$(n=0; for src in 'struct S { long a; static int f() { auto g = [] { return (int) sizeof(a); }; return g(); } };
int main() { return S::f() - 8; }' 'struct S { long a; static int f() { auto g = [] { return (int) sizeof(this->a); }; return g(); } };
int main() { return S::f() - 8; }' 'struct S { long a; int f() { auto g = [] { return (int) a; }; return g(); } };
int main() { S s{}; return s.f(); }' 'struct S { long a; int f() { auto g = [] { decltype(a) z = a; return (int) z; }; return g(); } };
int main() { S s{}; return s.f(); }'; do n=$((n + 1)); printf "$src\n" > luneval$n.cpp; "$ROOT/bin/cicilang++" -c luneval$n.cpp -o luneval$n.o 2>&1 | head -1; done)" "luneval2.cpp:1: error: invalid use of 'this' outside of a non-static member function
luneval3.cpp:1: error: 'this' cannot be implicitly captured in this context
luneval4.cpp:1: error: 'this' cannot be implicitly captured in this context"
check "C++: the forms that catch 1.6.28's broken copies (1.6.32): decltype and alignof of a member in a static member function's body, unevaluated, and a base's conversion function, which fits a scalar parameter, first; a pointer to another pointer type for a pointer to a pointer, and a namespace's object beside its extern C block's function of its name, each refused" "$(n=0; for src in 'struct S { long a; static int f() { decltype(a + 1) z = 1; return (int) z; } };
int main() { return S::f() - 1; }' 'struct S { long a; static int f() { return (int) alignof(decltype(a)); } };
int main() { return S::f() - 8; }' 'struct B { operator int() const { return 3; } };
struct D : B {};
static int f(int v) { return v; }
int main() { D d; return f(d) - 3; }' 'static int f(int **p) { return p != 0; }
int main() { char *c = 0; return f(&c); }' 'namespace n { extern "C" { int t(); } int t; }
int main() { return 0; }'; do n=$((n + 1)); printf "$src\n" > bcopy$n.cpp; "$ROOT/bin/cicilang++" -c bcopy$n.cpp -o bcopy$n.o 2>&1 | head -1; done)" "bcopy4.cpp:2: error: no matching function for call to 'f'
bcopy5.cpp:1: error: redefinition of 't' as different kind of symbol"
check "C++: a header of the program's own whose name clashes inside it is refused at the header's line, the header named, in clang++'s words (1.6.32, 1.6.42; 1.6.28's broken copies) -- through 1.6.41 the header kept its first kind and the file's own declaration of the other kind was refused at its line, and before 1.6.32 a header's later kind was taken and the file built" "$(printf 'int t(void);\nint t;\n' > kindh.h; printf '#include "kindh.h"\nint t;\nint main() { return 0; }\n' > kindh1.cpp; "$ROOT/bin/cicilang++" -c kindh1.cpp -o kindh1.o 2>&1 | grep error | head -1)" "./kindh.h:2: error: redefinition of 't' as different kind of symbol"
check "C: a bracketed attribute's error and unavailable are read in their own scope alone, as clang reads them (1.6.33): gnu::error, its __error__ and __gnu__ spellings, clang::unavailable and _Clang's, each a call refused -- after the same words with no scope or another one, which clang ignores and which were each a call refused, first" "$(n=0; for src in '[[error("boom")]] void f(void);
void f(void) {}
int main(void) { f(); return 0; }' '[[clang::error("boom")]] void f(void);
void f(void) {}
int main(void) { f(); return 0; }' '[[unavailable("no")]] void f(void);
void f(void) {}
int main(void) { f(); return 0; }' '[[gnu::unavailable("no")]] void f(void);
void f(void) {}
int main(void) { f(); return 0; }' '[[gnu::error("boom")]] void f(void);
int main(void) { f(); return 0; }' '[[gnu::__error__("boom")]] void f(void);
int main(void) { f(); return 0; }' '[[__gnu__::error("boom")]] void f(void);
int main(void) { f(); return 0; }' '[[clang::unavailable("no")]] void f(void);
int main(void) { f(); return 0; }' '[[_Clang::unavailable]] void f(void);
int main(void) { f(); return 0; }'; do n=$((n + 1)); printf "$src\n" > scattr$n.c; "$CICILI" -std=c23 -c scattr$n.c -o scattr$n.o 2>&1 | head -1; done)" "scattr5.c:2: error: call to 'f' declared with 'error' attribute: boom
scattr6.c:2: error: call to 'f' declared with 'error' attribute: boom
scattr7.c:2: error: call to 'f' declared with 'error' attribute: boom
scattr8.c:2: error: 'f' is unavailable: no
scattr9.c:2: error: 'f' is unavailable"
check "C++: a void value through a local's or a member's pointer or reference to a function, as an argument, in clang++'s words (1.6.27): a bare name's overloading takes no candidate, where the lowering worded it as a parameter's initialization, and a qualified name's and an ellipsis's keep their words" "$(n=0; for src in 'static void h() {}
static int g(int a) { return a; }
int main() { void (*fp)() = h; return g(fp()); }' 'static void h() {}
static int g(int a) { return a; }
int main() { void (&fr)() = h; return g(fr()); }' 'static void h() {}
static int g(int a) { return a; }
struct S { void (*p)(); };
int main() { S s{h}; return g(s.p()); }' 'static void h() {}
static int g(int a) { return a; }
static int g(double a) { return 2; }
int main() { void (*fp)() = h; return g(fp()); }' 'static void h() {}
namespace n { int g(int a); }
int main() { void (*fp)() = h; return n::g(fp()); }' '#include <cstdio>
static void h() {}
int main() { void (*fp)() = h; std::printf("x", fp()); return 0; }'; do n=$((n + 1)); printf "$src\n" > voidptr$n.cpp; "$ROOT/bin/cicilang++" -c voidptr$n.cpp -o voidptr$n.o 2>&1 | head -1; done)" "voidptr1.cpp:3: error: no matching function for call to 'g'
voidptr2.cpp:3: error: no matching function for call to 'g'
voidptr3.cpp:4: error: no matching function for call to 'g'
voidptr4.cpp:4: error: no matching function for call to 'g'
voidptr5.cpp:3: error: cannot initialize a parameter of type 'int' with an rvalue of type 'void'
voidptr6.cpp:3: error: cannot pass expression of type 'void' to variadic function"
check "C++: a void value through printf's ellipsis has the format's type in clang++'s words (1.6.27): its conversion by its place, a length, a width and a precision, a star's int, at printf's, fprintf's and snprintf's places of the format, and none past the conversions" "$(n=0; for src in '#include <cstdio>
static void f() {}
int main() { std::printf("%%d", f()); return 0; }' '#include <cstdio>
static void f() {}
int main() { std::printf("%%s %%ld", "a", f()); return 0; }' '#include <cstdio>
static void f() {}
int main() { printf("%%f %%p", 1.0, f()); return 0; }' '#include <cstdio>
static void f() {}
int main() { char b[8]; std::snprintf(b, 8, "%%u", f()); return 0; }' '#include <cstdio>
static void f() {}
int main() { std::fprintf(stderr, "%%c", f()); return 0; }' '#include <cstdio>
static void f() {}
int main() { std::printf("%%5.2hd %%zu %%llx", 1, (unsigned long)2, f()); return 0; }' '#include <cstdio>
static void f() {}
int main() { std::printf("%%*d %%Lf", 3, 4, f()); return 0; }' '#include <cstdio>
static void f() {}
int main() { std::printf("x", f()); return 0; }'; do n=$((n + 1)); printf "$src\n" > voidfmt$n.cpp; "$ROOT/bin/cicilang++" -c voidfmt$n.cpp -o voidfmt$n.o 2>&1 | head -1; done)" "voidfmt1.cpp:3: error: cannot pass expression of type 'void' to variadic function; expected type from format string was 'int'
voidfmt2.cpp:3: error: cannot pass expression of type 'void' to variadic function; expected type from format string was 'long'
voidfmt3.cpp:3: error: cannot pass expression of type 'void' to variadic function; expected type from format string was 'void *'
voidfmt4.cpp:3: error: cannot pass expression of type 'void' to variadic function; expected type from format string was 'unsigned int'
voidfmt5.cpp:3: error: cannot pass expression of type 'void' to variadic function; expected type from format string was 'int'
voidfmt6.cpp:3: error: cannot pass expression of type 'void' to variadic function; expected type from format string was 'unsigned long long'
voidfmt7.cpp:3: error: cannot pass expression of type 'void' to variadic function; expected type from format string was 'long double'
voidfmt8.cpp:3: error: cannot pass expression of type 'void' to variadic function"
check "C++: what 1.6.26's broken copies of its rules needed, in clang++'s words (1.6.27): a member template named with its class that none takes, a set of a plain member and a template, a namespace's template and the global one called with no argument, an unavailable declaration whose name another namespace shares, and an unavailable definition among overloads" "$(n=0; for src in 'struct S { template <class T> int t(T a); int k() { return S::t(); } };
int main() { return 0; }' 'struct S { template <class T> static int g(T a); };
int main() { return S::g(1, 2); }' 'struct S { template <class T> static int g(T a); };
int main() { return S::g(); }' 'struct S {
  static int h(int a) { return a; }
  template <class T> static int h(T a, T b) { return (int)(a + b); }
};
int main() { return S::h(1, 2, 3); }' 'namespace n { template <class T> void f(T a) {} }
int main() { n::f(); }' 'template <class T> void f(T a) {}
int main() { ::f(); }' 'namespace a { int h() { return 1; } }
namespace b { int h() __attribute__((unavailable("no"))); }
int main() { return b::h(); }' '[[clang::unavailable("y")]] int g(int) { return 1; }
int g(double) { return 2; }
int main() { return g(1); }'; do n=$((n + 1)); printf "$src\n" > need$n.cpp; "$ROOT/bin/cicilang++" -c need$n.cpp -o need$n.o 2>&1 | head -1; done)" "need1.cpp:1: error: no matching member function for call to 't'
need2.cpp:2: error: no matching function for call to 'g'
need3.cpp:2: error: no matching function for call to 'g'
need4.cpp:5: error: no matching function for call to 'h'
need5.cpp:2: error: no matching function for call to 'f'
need6.cpp:2: error: no matching function for call to 'f'
need7.cpp:3: error: 'h' is unavailable: no
need8.cpp:3: error: 'g' is unavailable: y"
check "C++: a functional cast through a class's typedef of a pointer to a floating type, its words by the cast's spelling and the target by its type, where clang++ spells the typedef, 'D' (aka 'double') (1.6.27, Not done)" "$(printf 'struct S { typedef double D; static int f(int *q) { return (int)D(q); } };\nint main() { return 0; }\n' > tcall.cpp; "$ROOT/bin/cicilang++" -c tcall.cpp -o tcall.o 2>&1 | head -1)" "tcall.cpp:1: error: functional-style cast from 'int *' to 'double' is not allowed"
check "the verdict is the driver's own line (0.302): an error that cocolog reports past the inputs fails the build, where the verdict's text in cocolog's trace of the goals left to run made it end with exit 0, no output file and no word" "$(mkdir -p fakecoco && printf '#!/bin/sh\necho "ERROR: ?-: a report raised an error"\necho "ERROR:   then _G236=:=0->write('"'"'cicilang: ok'"'"');write('"'"'cicilang: '"'"'),write(_G236),write('"'"' error(s)'"'"')"\necho "false."\n' > fakecoco/cocolog && chmod +x fakecoco/cocolog && printf 'int main(void) { return 0; }\n' > fakeok.c && COCOLOG="$PWD/fakecoco" "$CICILI" --no-kb fakeok.c -o fakeok > /dev/null 2>&1; echo "exit $?")" "exit 1"
# A NAME USED BEFORE ANY DECLARATION OF IT (1.1.2; the Ambitious program's finding 43): a call of a function that the file
# defines further down was lowered by the later definition's type, where clang refuses it, and so were a name used as a value
# before its declaration and an enumerator before its enum; a name that nothing declares was refused in the words of a form
# not done -- each refused in clang's words at the line of its use, at C17 and at C23, and a unit so refused is not kept
printf 'static inline int from_hdr(int x) { return x * 3; }\n' > undeclhdr.h
check "a name used before any declaration of it is refused in clang's words at the line of its use (1.1.2, finding 43): a call of a function defined further down, static and not, of a K&R definition, in sizeof, a statement expression, a list and a conditional, over a tag of its name; a function's name, an object's address and an enumerator used as values, through parentheses, in typeof and in a body; the first of two; a call after another function's own declaration; a call before the #include of its header; a call after an instance's C text was read; a later block's enumerator; a parameter's bound before the parameter" "$(n=0; for body in 'int g0;\nstatic int f(void) { return later(2, 3); }\nstatic int later(int a, int b) { return a + b; }\nint main(void) { return f(); }' 'int g0;\nint f(void) { return later(2); }\nint later(int a) { return a; }\nint main(void) { return f(); }' 'int g0;\nint f(void) { return knr(1, 2); }\nint knr(a, b) int a; int b; { return a + b; }\nint main(void) { return f(); }' 'int g0;\nunsigned long f(void) { return sizeof(later(1)); }\nint later(int a) { return a; }\nint main(void) { return (int)f(); }' 'int g0;\nint f(void) { return ({ int t = later(2); t; }); }\nint later(int a) { return a; }\nint main(void) { return f(); }' 'int g0;\nint f(void) { int a[2] = { 1, later(2) }; return a[1]; }\nint later(int a) { return a; }\nint main(void) { return f(); }' 'int g0;\nint f(int c) { return c ? later(1) : 0; }\nint later(int a) { return a; }\nint main(void) { return f(1); }' 'struct later { int a; };\nstatic int f(void) { return later(1); }\nstatic int later(int a) { return a; }\nint main(void) { return f(); }' 'int g0;\nstatic int (*fp)(int) = later;\nstatic int later(int a) { return a + 1; }\nint main(void) { return fp(1); }' 'int g0;\nstatic int *p = &later_var;\nstatic int later_var = 4;\nint main(void) { return *p; }' 'int g0;\nstatic int f(void) { return B; }\nenum { A = 1, B = 2 };\nint main(void) { return f(); }' 'int g0;\nstatic int f(void) { return (later)(1); }\nstatic int later(int a) { return a; }\nint main(void) { return f(); }' 'int g0;\nstatic void f(void) { __typeof__(later) *q = 0; (void)q; }\nstatic int later(int a) { return a; }\nint main(void) { f(); return 0; }' 'int (*fp)(int);\nstatic void set(void) { fp = later; }\nstatic int later(int a) { return a + 7; }\nint main(void) { set(); return fp(1); }' 'int g0;\nstatic int f(void) { return second(1); }\nstatic int g(void) { return first_v; }\nstatic int second(int a) { return a; }\nstatic int first_v = 2;\nint main(void) { return f() + g(); }' 'static int f(void) { extern int g(int); return g(1); }\nstatic int h(void) { return g(2); }\nint g(int a) { return a * 10; }\nint main(void) { return f() + h(); }' 'int g0;\nstatic int f(void) { return from_hdr(2); }\n#include "undeclhdr.h"\nint main(void) { return f(); }' '#include <vector.pl>\nstatic int f(void) { vector<int> v = [1]; return (int)size(v) + later(1); }\nstatic int later(int a) { return a; }\nint main(void) { return f(); }' 'int g0;\nstatic int f(void) { return B; }\nstatic int g(void) { enum { A = 1, B = 2 }; return A; }\nint main(void) { return f() + g(); }' 'int g0;\nstatic int lead(int a[out], int out) { return a[0] + out; }\nint out = 13;\nint main(void) { int b[1] = { 1 }; return lead(b, 1); }'; do n=$((n + 1)); printf '%b\n' "$body" > undecl$n.c; "$CICILI" -std=c17 -fsyntax-only undecl$n.c 2>&1 | head -1; done)" "undecl1.c:2: error: call to undeclared function 'later'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
undecl2.c:2: error: call to undeclared function 'later'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
undecl3.c:2: error: call to undeclared function 'knr'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
undecl4.c:2: error: call to undeclared function 'later'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
undecl5.c:2: error: call to undeclared function 'later'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
undecl6.c:2: error: call to undeclared function 'later'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
undecl7.c:2: error: call to undeclared function 'later'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
undecl8.c:2: error: call to undeclared function 'later'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
undecl9.c:2: error: use of undeclared identifier 'later'
undecl10.c:2: error: use of undeclared identifier 'later_var'
undecl11.c:2: error: use of undeclared identifier 'B'
undecl12.c:2: error: use of undeclared identifier 'later'
undecl13.c:2: error: use of undeclared identifier 'later'
undecl14.c:2: error: use of undeclared identifier 'later'
undecl15.c:2: error: call to undeclared function 'second'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
undecl16.c:2: error: call to undeclared function 'g'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
undecl17.c:2: error: call to undeclared function 'from_hdr'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
undecl18.c:2: error: call to undeclared function 'later'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
undecl19.c:2: error: use of undeclared identifier 'B'
undecl20.c:2: error: use of undeclared identifier 'out'"
check "... and at C23, where a call's words are a use's (1.1.2)" "$(n=0; for body in 'int g0;\nstatic int f(void) { return later(2, 3); }\nstatic int later(int a, int b) { return a + b; }\nint main(void) { return f(); }' 'int g0;\nstatic int (*fp)(int) = later;\nstatic int later(int a) { return a + 1; }\nint main(void) { return fp(1); }'; do n=$((n + 1)); printf '%b\n' "$body" > undecl23_$n.c; "$CICILI" -std=c23 -fsyntax-only undecl23_$n.c 2>&1 | head -1; done)" "undecl23_1.c:2: error: use of undeclared identifier 'later'
undecl23_2.c:2: error: use of undeclared identifier 'later'"
check "a name that nothing declares is refused in clang's words at its line (1.1.2): a call, a value, an assignment's left side, printf with no <stdio.h>, a call at C23; an enumerator called, clang's called object (1.6.74)" "$(n=0; for body in 'int main(void) {\n  int x = 1;\n  return nowhere(x);\n}' 'int main(void) {\n  int x = 1;\n  return x + nothing;\n}' 'int main(void) {\n  nothing = 1;\n  return 0;\n}' 'int main(void) {\n  printf("x");\n  return 0;\n}' 'enum { B = 1 };\nint main(void) {\n  return B(1);\n}'; do n=$((n + 1)); printf '%b\n' "$body" > nodecl$n.c; "$CICILI" -std=c17 -fsyntax-only nodecl$n.c 2>&1 | head -1; done; printf '%b\n' 'int main(void) {\n  int x = 1;\n  return nowhere(x);\n}' > nodecl6.c; "$CICILI" -std=c23 -fsyntax-only nodecl6.c 2>&1 | head -1)" "nodecl1.c:3: error: call to undeclared function 'nowhere'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
nodecl2.c:3: error: use of undeclared identifier 'nothing'
nodecl3.c:2: error: use of undeclared identifier 'nothing'
nodecl4.c:2: error: call to undeclared library function 'printf' with type 'int (const char *, ...)'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
nodecl5.c:3: error: called object type 'int' is not a function or function pointer
nodecl6.c:3: error: use of undeclared identifier 'nowhere'"
check "C++: a name that nothing declares, in clang++'s words (1.6.27): a call, a value, an operand, a member's body, a place, an argument and sizeof's operand are use of undeclared identifier, which was undeclared(nowhere) and sizeof(id(nowhere)), and a qualified name no member named in a namespace, the global one, a nested one and std -- std::ref with no <functional> among them, as libc++ 23 has it -- and a template's argument, which was cannot_deduce at no line" "$(n=0; for src in 'int main() { return nowhere(1); }' 'int main() { return nowhere; }' 'int main() { int x = nowhere + 1; return x; }' 'struct S { int k() { return nowhere(2); } };
int main() { return 0; }' 'int main() { nowhere = 3; return 0; }' 'int f(int a) { return a; }
int main() { return f(nowhere); }' 'int main() { return sizeof(nowhere); }' 'namespace n { int f(); }
int main() { return n::nowhere(); }' 'int main() { return ::nowhere(); }' 'namespace a { namespace b { int f(); } }
int main() { return a::b::nowhere(); }' '#include <cstdio>
int main() { return std::nothere(1); }' '#include <utility>
int main() { int c = 1; auto r = std::ref(c); return r; }' 'template <class T> int t(T a) { return a; }
int main() { return t(nowhere); }'; do n=$((n + 1)); printf "$src\n" > undecl$n.cpp; "$ROOT/bin/cicilang++" -c undecl$n.cpp -o undecl$n.o 2>&1 | head -1; done)" "undecl1.cpp:1: error: use of undeclared identifier 'nowhere'
undecl2.cpp:1: error: use of undeclared identifier 'nowhere'
undecl3.cpp:1: error: use of undeclared identifier 'nowhere'
undecl4.cpp:1: error: use of undeclared identifier 'nowhere'
undecl5.cpp:1: error: use of undeclared identifier 'nowhere'
undecl6.cpp:2: error: use of undeclared identifier 'nowhere'
undecl7.cpp:1: error: use of undeclared identifier 'nowhere'
undecl8.cpp:2: error: no member named 'nowhere' in namespace 'n'
undecl9.cpp:1: error: no member named 'nowhere' in the global namespace
undecl10.cpp:2: error: no member named 'nowhere' in namespace 'a::b'
undecl11.cpp:2: error: no member named 'nothere' in namespace 'std'
undecl12.cpp:2: error: no member named 'ref' in namespace 'std'
undecl13.cpp:2: error: use of undeclared identifier 'nowhere'"
check "a unit so refused is not kept: a second build is refused again, and the file put right builds and runs (1.1.2)" "$(printf 'int g0;\nstatic int f(void) { return later(2); }\nstatic int later(int a) { return a; }\nint main(void) { return f(); }\n' > undeclkb.c; "$CICILI" -c undeclkb.c -o undeclkb.o 2>&1 | head -1; "$CICILI" -c undeclkb.c -o undeclkb.o 2>&1 | head -1; sleep 1; printf 'int g0;\nstatic int later(int a);\nstatic int f(void) { return later(2); }\nstatic int later(int a) { return a; }\nint main(void) { return f(); }\n' > undeclkb.c; "$CICILI" undeclkb.c -o undeclkb && ./undeclkb; echo "exit $?")" "undeclkb.c:2: error: call to undeclared function 'later'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
undeclkb.c:2: error: call to undeclared function 'later'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
exit 2"
# THE OPERANDS THAT AN OPERATOR TAKES (1.6.1; C17 6.5.3.3/1, 6.5.5/2, 6.5.6/2 and /3, 6.5.7/2, 6.5.10/2 to 6.5.12/2): each
# form that C refuses is refused in clang's words at its line -- a pointer, a floating value, a record or an array where
# an operator takes an integer or an arithmetic value, two pointers added, an integer less a pointer, two pointers to
# incompatible types subtracted, the compound assignments of the same pairs, and `-', `+' and `~' over a pointer and `~'
# over a floating value. Through 1.6.0 each was lowered over the operands' bits with no word
ops_pre='struct P { int x; };\nint main(void) { int k = 3, a[3] = { 1, 2, 3 }; double d = 2.5; char c = 1; const char *s = "x"; int *p = &k, *q = &k; char *r = 0; struct P sp = { 1 }; void (*fp)(void) = 0;'
check "an operator over operands that C refuses is refused in clang's words at the line of the operator (1.6.1): a shift by a pointer, a pointer in a shift, a product, a quotient, a remainder and a bit operation, two pointers added, an integer less a pointer, two pointers to incompatible types subtracted, a pointer and a double, a double in a remainder, a shift and a bit operation, a unary -, ~ and + over a pointer, ~ over a double, the compound assignments, an array, a char shifted by a pointer, a function pointer and a struct" "$(n=0; for body in 'int x = 1 << s;' 'long x = (long)(p << 1);' 'long x = (long)(p >> k);' 'long x = (long)(p * 2);' 'long x = (long)(2 * p);' 'long x = (long)(p / 2);' 'long x = (long)(p % 2);' 'long x = (long)(p & 1);' 'long x = (long)(p | 1);' 'long x = (long)(p ^ 1);' 'long x = (long)(p + q);' 'long x = (long)(1 - p);' 'long x = (long)(p - r);' 'long x = (long)(p + d);' 'double x = d % 2;' 'double x = d << 1;' 'int x = 1 & d;' 'long x = (long)-p;' 'long x = (long)~p;' 'double x = ~d;' 'long x = (long)+p;' 'p *= 2;' 'p <<= 1;' 'p += q;' 'p -= d;' 'long x = (long)(a * 2);' 'long x = (long)(a % 2);' 'long x = (long)(c << s);' 'long x = (long)(fp * 2);' 'int x = sp * 2;' 'int x = sp + 1;'; do n=$((n + 1)); printf '%b\n    %s\n    return 0; }\n' "$ops_pre" "$body" > ops$n.c; "$CICILI" -std=c17 -fsyntax-only ops$n.c 2>&1 | head -1; done)" "ops1.c:3: error: invalid operands to binary expression ('int' and 'const char *')
ops2.c:3: error: invalid operands to binary expression ('int *' and 'int')
ops3.c:3: error: invalid operands to binary expression ('int *' and 'int')
ops4.c:3: error: invalid operands to binary expression ('int *' and 'int')
ops5.c:3: error: invalid operands to binary expression ('int' and 'int *')
ops6.c:3: error: invalid operands to binary expression ('int *' and 'int')
ops7.c:3: error: invalid operands to binary expression ('int *' and 'int')
ops8.c:3: error: invalid operands to binary expression ('int *' and 'int')
ops9.c:3: error: invalid operands to binary expression ('int *' and 'int')
ops10.c:3: error: invalid operands to binary expression ('int *' and 'int')
ops11.c:3: error: invalid operands to binary expression ('int *' and 'int *')
ops12.c:3: error: invalid operands to binary expression ('int' and 'int *')
ops13.c:3: error: 'int *' and 'char *' are not pointers to compatible types
ops14.c:3: error: invalid operands to binary expression ('int *' and 'double')
ops15.c:3: error: invalid operands to binary expression ('double' and 'int')
ops16.c:3: error: invalid operands to binary expression ('double' and 'int')
ops17.c:3: error: invalid operands to binary expression ('int' and 'double')
ops18.c:3: error: invalid argument type 'int *' to unary expression
ops19.c:3: error: invalid argument type 'int *' to unary expression
ops20.c:3: error: invalid argument type 'double' to unary expression
ops21.c:3: error: invalid argument type 'int *' to unary expression
ops22.c:3: error: invalid operands to binary expression ('int *' and 'int')
ops23.c:3: error: invalid operands to binary expression ('int *' and 'int')
ops24.c:3: error: invalid operands to binary expression ('int *' and 'int *')
ops25.c:3: error: invalid operands to binary expression ('int *' and 'double')
ops26.c:3: error: invalid operands to binary expression ('int[3]' and 'int')
ops27.c:3: error: invalid operands to binary expression ('int[3]' and 'int')
ops28.c:3: error: invalid operands to binary expression ('char' and 'const char *')
ops29.c:3: error: invalid operands to binary expression ('void (*)(void)' and 'int')
ops30.c:3: error: invalid operands to binary expression ('struct P' and 'int')
ops31.c:3: error: invalid operands to binary expression ('struct P' and 'int')"
# A COMMA, A CONDITIONAL, AN ASSIGNMENT, A STEP AND A MEMBER OF A VALUE ARE NO LVALUES IN C (1.6.13; C17 6.5.2.3/3,
# 6.5.15, 6.5.16/3, 6.5.17, 6.5.2.4 and 6.5.3.1; ccl_c_no_lvalue/1): an assignment to one, a step of one and its address
# are refused in clang's words at the line, by the lowering and by the check's address. Through 1.6.12 the lowering
# took `(c ? a : b) = 5' -- the conditional's place is C++'s -- the check refused `int *p = &(c ? a : b);' as a plain
# pointer never consumed, and the rest were refused by name, `not lowered yet: lvalue(comma(...))'
nlv_pre='struct S { int m; }; struct S h(void) { struct S s = { 1 }; return s; }\nint main(int argc, char **argv) { (void)argv; int a = 1, b = 2; struct S s1 = { 1 }, s2 = { 2 }; (void)s1; (void)b;'
check "a comma, a conditional, an assignment, a step and a member of a value are no lvalues in C (1.6.13): an assignment to one, a step of one and its address are refused in clang's words at the line" "$(n=0; for body in '(argc > 0 ? a : b) = 5;' '(a, b) = 5;' '(a = 1) = 2;' '++(++a);' '(argc > 0 ? a : b)++;' '(a, b) += 1;' '--(a = 1);' '(a++)--;' '(argc > 0 ? s1 : s2).m = 5;' '(a, s2).m = 5;' 'h().m = 5;' 'int *p = &(argc > 0 ? a : b); (void)p;' 'int *p = &(a, b); (void)p;' 'int *p = &(a = 1); (void)p;' 'int *p = &++a; (void)p;' 'int *p = &(a++); (void)p;' 'int *p = &(a, s2).m; (void)p;' 'int *p = &h().m; (void)p;'; do n=$((n + 1)); printf '%b\n    %s\n    return 0; }\n' "$nlv_pre" "$body" > nlv$n.c; "$CICILI" -std=c17 -fsyntax-only nlv$n.c 2>&1 | head -1; done)" "nlv1.c:3: error: expression is not assignable
nlv2.c:3: error: expression is not assignable
nlv3.c:3: error: expression is not assignable
nlv4.c:3: error: expression is not assignable
nlv5.c:3: error: expression is not assignable
nlv6.c:3: error: expression is not assignable
nlv7.c:3: error: expression is not assignable
nlv8.c:3: error: expression is not assignable
nlv9.c:3: error: expression is not assignable
nlv10.c:3: error: expression is not assignable
nlv11.c:3: error: expression is not assignable
nlv12.c:3: error: cannot take the address of an rvalue of type 'int'
nlv13.c:3: error: cannot take the address of an rvalue of type 'int'
nlv14.c:3: error: cannot take the address of an rvalue of type 'int'
nlv15.c:3: error: cannot take the address of an rvalue of type 'int'
nlv16.c:3: error: cannot take the address of an rvalue of type 'int'
nlv17.c:3: error: cannot take the address of an rvalue of type 'int'
nlv18.c:3: error: cannot take the address of an rvalue of type 'int'"
# A CONST-QUALIFIED PLACE IS NO MODIFIABLE LVALUE IN C (1.6.22; C17 6.3.2.1/1, 6.5.16/2, 6.5.2.4/1 and 6.5.3.1/1;
# ir_c_const_place/2): an assignment, a compound assignment and a step of one are refused in clang's words at the line --
# the variable that makes the place const named, through a member, an element and `->', a const member by itself, a
# struct with one assigned whole by the member, any other place read-only -- and a store through a const pointer to a
# plain object, a member that is not const and a pointer to const given a new target stay. Through 1.6.21 each built
cst_pre='struct S { int x; }; struct C { const int x; int y; };\nint main(void) { int b = 1; (void)b;'
check "a const-qualified place is no modifiable lvalue in C (1.6.22): an assignment, a compound assignment and a step of one are refused in clang's words" "$(n=0; for body in 'const int a = 1; a = 2;' 'const int a = 1; a += 2;' 'const int a = 1; a++;' 'const int a = 1; --a;' 'const int *p = &b; *p = 3;' 'const int *p = &b; p[0] = 3;' 'const int arr[2] = {1, 2}; arr[0] = 3;' 'const struct S s = {1}; s.x = 2;' 'struct S t = {1}; const struct S *p = &t; p->x = 2;' 'struct C s = {1, 2}; s.x = 3;' 'struct C s = {1, 2}, u = {3, 4}; s = u;' 'int *const cp = &b; cp = 0;' 'int *const cp = &b; *cp = 4; struct C s = {1, 2}; s.y = 5; const int *p = &b; p = &s.y; (void)p;'; do n=$((n + 1)); printf '%b\n    %s\n    return 0; }\n' "$cst_pre" "$body" > cst$n.c; o=$("$CICILI" -std=c17 -fsyntax-only cst$n.c 2>&1 | head -1); [ -n "$o" ] && echo "$o" || echo "cst$n.c: builds"; done)" "cst1.c:3: error: cannot assign to variable 'a' with const-qualified type 'const int'
cst2.c:3: error: cannot assign to variable 'a' with const-qualified type 'const int'
cst3.c:3: error: cannot assign to variable 'a' with const-qualified type 'const int'
cst4.c:3: error: cannot assign to variable 'a' with const-qualified type 'const int'
cst5.c:3: error: read-only variable is not assignable
cst6.c:3: error: read-only variable is not assignable
cst7.c:3: error: cannot assign to variable 'arr' with const-qualified type 'const int[2]'
cst8.c:3: error: cannot assign to variable 's' with const-qualified type 'const struct S'
cst9.c:3: error: cannot assign to variable 'p' with const-qualified type 'const struct S *'
cst10.c:3: error: cannot assign to non-static data member 'x' with const-qualified type 'const int'
cst11.c:3: error: cannot assign to variable 's' with const-qualified data member 'x'
cst12.c:3: error: cannot assign to variable 'cp' with const-qualified type 'int *const'
cst13.c: builds"
# AN OPERATOR'S VALUE IS NO LVALUE IN C EITHER (1.6.22; C17 6.5.3.2 to 6.5.14; ccl_c_rvalue_form/1): an assignment to a
# binary or a unary operator's value, a step of one and its address are refused in clang's words, an assignment to a cast
# in its own, a member of two structs' operator gives `invalid operands', where it was `lvalue(bin(...))', and `->' over a
# struct or an int is clang's `member reference type ... is not a pointer', where it was `not_a_pointer(...)'
opv_pre='struct S { int m; };\nint main(void) { int a = 1, b = 2; struct S s1 = { 1 }, s2 = { 2 }; (void)s1; (void)s2; (void)b;'
check "an operator's value is no lvalue in C (1.6.22): an assignment to one, a step of one, its address, a member of two structs' operator and -> over no pointer are refused in clang's words" "$(n=0; for body in '(a + b) = 3;' '(a * b) += 1;' '-a = 1;' '(!a)++;' '--(~a);' 'int *q = &(a + b); (void)q;' 'int *q = &-a; (void)q;' 'int **q = &(&a); (void)q;' '(int)a = 1;' 'int *q = &(int)a; (void)q;' 'a = (s1 * s2).m;' 'a = (s1 + s2).m;' 'a = s1->m;' 's1->m = 2;' 'a = a->m;'; do n=$((n + 1)); printf '%b\n    %s\n    return 0; }\n' "$opv_pre" "$body" > opv$n.c; "$CICILI" -std=c17 -fsyntax-only opv$n.c 2>&1 | head -1; done)" "opv1.c:3: error: expression is not assignable
opv2.c:3: error: expression is not assignable
opv3.c:3: error: expression is not assignable
opv4.c:3: error: expression is not assignable
opv5.c:3: error: expression is not assignable
opv6.c:3: error: cannot take the address of an rvalue of type 'int'
opv7.c:3: error: cannot take the address of an rvalue of type 'int'
opv8.c:3: error: cannot take the address of an rvalue of type 'int *'
opv9.c:3: error: assignment to cast is illegal, lvalue casts are not supported
opv10.c:3: error: cannot take the address of an rvalue of type 'int'
opv11.c:3: error: invalid operands to binary expression ('struct S' and 'struct S')
opv12.c:3: error: invalid operands to binary expression ('struct S' and 'struct S')
opv13.c:3: error: member reference type 'struct S' is not a pointer; did you mean to use '.'?
opv14.c:3: error: member reference type 'struct S' is not a pointer; did you mean to use '.'?
opv15.c:3: error: member reference type 'int' is not a pointer"
# C++: A SCALAR PRVALUE HAS NO ADDRESS AND IS NO PLACE, AND A CONSTEXPR VARIABLE'S INITIALIZER IS A CONSTANT (1.6.22;
# [expr.unary.op]/3, [expr.ass]/1, [expr.pre.incr]/1, [dcl.constexpr]/10; cpp_scalar_prvalue_call/2, cpp_constexpr_folds/4):
# `h() = 4', `h() += 1', a step of `h()' and `&h()' over `int h()' are refused in clang++'s words, and a constexpr
# variable whose fold calls a function that is not constexpr or reaches a trap; a reference's call is a place, and a fold
# that holds stays. Through 1.6.21 the assignment and the step ran on a temporary, the address was `plain pointer not
# consumed', and the constexpr variables ran their initializers at run time
cpv_pre='int h() { return 3; }\nint &hr() { static int v; return v; }\nconstexpr int f(int x) { return x > 0 ? x : (__builtin_trap(), 0); }'
check "C++: a scalar prvalue has no address and is no place, and a constexpr variable's initializer is a constant (1.6.22), in clang++'s words" "$(n=0; for body in 'int main() { h() = 4; return 0; }' 'int main() { h() += 1; return 0; }' 'int main() { h()++; return 0; }' 'int main() { --h(); return 0; }' 'int main() { int *p = &h(); return *p; }' 'constexpr int g = h();\nint main() { return g; }' 'constexpr int g = f(-1);\nint main() { return g; }' 'constexpr int g = f(2);\nint main() { hr() = 4; ++hr(); int *p = &hr(); return *p + g - h(); }'; do n=$((n + 1)); printf '%b\n%b\n' "$cpv_pre" "$body" > cpv$n.cpp; o=$("$ROOT/bin/cicilang++" -std=c++17 -c cpv$n.cpp -o cpv$n.o 2>&1 | head -1); [ -n "$o" ] && echo "$o" || echo "cpv$n.cpp: builds"; done)" "cpv1.cpp:4: error: expression is not assignable
cpv2.cpp:4: error: expression is not assignable
cpv3.cpp:4: error: expression is not assignable
cpv4.cpp:4: error: expression is not assignable
cpv5.cpp:4: error: cannot take the address of an rvalue of type 'int'
cpv6.cpp:4: error: constexpr variable 'g' must be initialized by a constant expression
cpv7.cpp:4: error: constexpr variable 'g' must be initialized by a constant expression
cpv8.cpp: builds"
# C++: A BUILT-IN OPERATOR OVER A PLAIN STRUCT, AND `*' OVER AN INTEGER, IN THE PROGRAM'S OWN CODE ARE REFUSED IN CLANG++'S
# WORDS (1.6.22; [expr.unary.op], [expr.arith.conv]; cpp_builtin_op_words/4), as C's lowering words them, and `->' over a
# plain struct; they were `no_operator(...)', `deref_of_arithmetic(...)' and `not_a_pointer(...)', and `!s' reached LLVM's
# parser. A struct read by its members stays
bop_pre='struct S { int m; };\nint main() { S s = {1};'
check "C++: a built-in operator over a plain struct, and * over an integer, are refused in clang++'s words (1.6.22)" "$(n=0; for body in 'return *s;' 'S t = -s; return t.m;' 'return !s;' 'return (s + 1).m;' 'int x = 1; return *x;' 'return s->m;' 'S t = s; return t.m + (s.m > 0 ? 1 : 0);'; do n=$((n + 1)); printf '%b\n  %s }\n' "$bop_pre" "$body" > bop$n.cpp; o=$("$ROOT/bin/cicilang++" -std=c++17 -c bop$n.cpp -o bop$n.o 2>&1 | head -1); [ -n "$o" ] && echo "$o" || echo "bop$n.cpp: builds"; done)" "bop1.cpp:3: error: indirection requires pointer operand ('S' invalid)
bop2.cpp:3: error: invalid argument type 'S' to unary expression
bop3.cpp:3: error: invalid argument type 'S' to unary expression
bop4.cpp:3: error: invalid operands to binary expression ('S' and 'int')
bop5.cpp:3: error: indirection requires pointer operand ('int' invalid)
bop6.cpp:3: error: member reference type 'S' is not a pointer; did you mean to use '.'?
bop7.cpp: builds"
# C++: A MEMBER'S INITIALIZER THAT NO CONSTRUCTOR TAKES IS CLANG++'S `no matching constructor for initialization of 'M''
# (1.6.22), at clang++'s line; it was `not lowered yet: member_not_constructed(m, 'M', 2)'
check "C++: a member's initializer that no constructor takes is refused in clang++'s words (1.6.22)" "$(printf 'struct M { int v; M(int x) : v(x) {} };\nstruct N {\n  M m;\n  N() : m(1, 2) {}\n};\nint main() { N n; return n.m.v; }\n' > mnc.cpp; "$ROOT/bin/cicilang++" -std=c++17 -c mnc.cpp -o mnc.o 2>&1 | head -1)" "mnc.cpp:4: error: no matching constructor for initialization of 'M'"
# ... AND A REFUSAL IN THE BODY OF THE PROGRAM'S FUNCTION TEMPLATE HAS THE BODY'S WORDS (1.6.22, dr_inner_worded/2), at the
# template's line, where it was `not lowered yet: instance_refused('mk.M', void_cast_class(functional, 'M'))'
check "C++: a refusal in a function template's body has the body's words (1.6.22)" "$(printf 'void f() {}\nstruct M { int v; M(int x) : v(x) {} };\ntemplate <class T0> T0 mk() { return T0(f()); }\nint main() { M m = mk<M>(); return m.v; }\n' > tinst.cpp; "$ROOT/bin/cicilang++" -std=c++17 -c tinst.cpp -o tinst.o 2>&1 | head -1)" "tinst.cpp:3: error: no matching conversion for functional-style cast from 'void' to 'M'"
# C++: A CONDITION OVER A PLAIN STRUCT IS NO BOOL (1.6.22; [conv]/4; cpp_cond_bool/2, cpp_logic_bool/5): an if's, a loop's,
# a conditional's and an operand of && and ||, in clang++'s words, where they reached LLVM's parser; `!s' has the unary
# operator's words, and a free operator&& that takes the operands is called
check "C++: a condition over a plain struct is refused in clang++'s words, the operands of && and || too, and a free operator&& is called (1.6.22)" "$(n=0; for body in 'if (s) return 1;' 'while (s) return 1;' 'return s ? 1 : 2;' 'for (; s; ) return 1;' 'do { } while (s);' 'return !s;' 'return s && 1;' 'return 1 || s;'; do n=$((n + 1)); printf 'struct S { int a; };\nint main() {\n  S s{1};\n  %s\n  return 0;\n}\n' "$body" > cnd$n.cpp; o=$("$ROOT/bin/cicilang++" -std=c++17 -c cnd$n.cpp -o cnd$n.o 2>&1 | head -1); [ -n "$o" ] && echo "$o" || echo "cnd$n.cpp: builds"; done; printf 'struct S { int a; };\nbool operator&&(S x, int y) { return x.a > y; }\nint main() { S s{3}; return (s && 1) ? 7 : 0; }\n' > cndfree.cpp; "$ROOT/bin/cicilang++" -std=c++17 cndfree.cpp -o cndfree 2>&1 && ./cndfree; echo "exit $?")" "cnd1.cpp:4: error: value of type 'S' is not contextually convertible to 'bool'
cnd2.cpp:4: error: value of type 'S' is not contextually convertible to 'bool'
cnd3.cpp:4: error: value of type 'S' is not contextually convertible to 'bool'
cnd4.cpp:4: error: value of type 'S' is not contextually convertible to 'bool'
cnd5.cpp:4: error: value of type 'S' is not contextually convertible to 'bool'
cnd6.cpp:4: error: invalid argument type 'S' to unary expression
cnd7.cpp:4: error: value of type 'S' is not contextually convertible to 'bool'
cnd8.cpp:4: error: value of type 'S' is not contextually convertible to 'bool'
exit 7"
# C++: A CONST-QUALIFIED PLACE IS NO MODIFIABLE LVALUE (1.6.23; [expr.ass]/1; cpp_const_assign/2), in clang++'s words, which
# are clang's: a const variable, a place through a pointer to const, a const member, a member of a const object, a
# reference to const, a step and a compound assignment; a constructor's member initializers, a const global's, a static
# member's and a static local's dynamic initialization, and a pointer to const given a new target build
cq_pre='struct S { int m; const int x; S() : m(0), x(1) {} };\nint h() { return 3; }\nconst int g = h();\nint main() {\n  int x = 0;\n  const int a = 1;\n  const int *p = &x;\n  S s;\n  const S s2;\n  const int &cr = x;\n'
check "C++: a const-qualified place is no modifiable lvalue, in clang++'s words, and what initializes one builds (1.6.23)" "$(n=0; for body in 'a = 2;' '*p = 3;' 's.x = 2;' 's2.m = 1;' 'cr = 5;' '++a;' 'a += 1;' 'p = &x + 0; return *p + s.x + g + a + cr - 5;'; do n=$((n + 1)); printf "$cq_pre  %s\n  return 0;\n}\n" "$body" > cq$n.cpp; o=$("$ROOT/bin/cicilang++" -std=c++17 cq$n.cpp -o cq$n 2>&1 | head -1); if [ -n "$o" ]; then echo "$o"; else ./cq$n; echo "cq$n: exit $?"; fi; done)" "cq1.cpp:11: error: cannot assign to variable 'a' with const-qualified type 'const int'
cq2.cpp:11: error: read-only variable is not assignable
cq3.cpp:11: error: cannot assign to non-static data member 'x' with const-qualified type 'const int'
cq4.cpp:11: error: cannot assign to variable 's2' with const-qualified type 'const S'
cq5.cpp:11: error: cannot assign to variable 'cr' with const-qualified type 'const int &'
cq6.cpp:11: error: cannot assign to variable 'a' with const-qualified type 'const int'
cq7.cpp:11: error: cannot assign to variable 'a' with const-qualified type 'const int'
cq8: exit 0"
# C++: A CONSTEXPR VARIABLE WHOSE EVALUATION REACHES __builtin_unreachable() IS REFUSED (1.6.23; [expr.const]/5; the
# evaluator's trap, cpp_eval_reduce/3), at file scope and in a block, in clang++'s words; it was answered as nothing
check "C++: a constexpr variable whose evaluation reaches __builtin_unreachable() is refused in clang++'s words (1.6.23)" "$(printf 'constexpr int f(int x) { if (x < 0) __builtin_unreachable(); return x; }\nconstexpr int g = f(-1);\nint main() { return g; }\n' > unr1.cpp; "$ROOT/bin/cicilang++" -std=c++17 -c unr1.cpp -o unr1.o 2>&1 | head -1; printf 'int main() {\n  constexpr int f2 = [](int x) { if (x < 0) __builtin_unreachable(); return x; }(-1);\n  return f2;\n}\n' > unr2.cpp; "$ROOT/bin/cicilang++" -std=c++17 -c unr2.cpp -o unr2.o 2>&1 | head -1)" "unr1.cpp:2: error: constexpr variable 'g' must be initialized by a constant expression
unr2.cpp:2: error: constexpr variable 'f2' must be initialized by a constant expression"
# C: POINTERS OF INCOMPATIBLE TYPES ARE REFUSED IN CLANG'S WORDS (1.6.23; C17 6.5.16.1/1; ir_ptr_clash/4), as clang 20 and
# later refuse them: a pointee of another type, a nested pointer's, an array's, a struct's, a function's; a qualifier that
# is discarded, at any level, the sign of an integer pointee, a void pointer, an enumeration's own integer type and a
# wide literal for its typedef's pointer are taken, as clang warns of them or says nothing; and each of the four sites
check "C: pointers of incompatible types are refused in clang's words, at the four sites, and what clang only warns of builds (1.6.23)" "$(n=0; for body in 'char *cp = 0; int *ip = cp; (void)ip;' 'char *cp = 0; unsigned char *up = cp; (void)up;' 'int *a = 0; unsigned *b = a; (void)b;' 'const char *c = 0; char *d = c; (void)d;' 'char **pp = 0; const char **qq = pp; (void)qq;' 'int **ii = 0; unsigned **uu = ii; (void)uu;' 'void *v = 0; int *w = v; (void)w;' 'char arr[4]; int *ap = arr; (void)ap;' 'int (*fp)(int) = 0; void (*gp)(void) = fp; (void)gp;' 'struct A { int a; } sa; struct B { int b; } *bp = &sa; (void)bp;' 'int k = 0; long *lp = &k; (void)lp;' 'int *p1 = 0; char *c3; c3 = p1; (void)c3;' 'int (*a6)[3] = 0; int (*a7)[4] = a6; (void)a7;' 'enum E { E0 } *ep = 0; unsigned *u8 = ep; (void)u8;' 'const unsigned short *w16 = u"ab"; (void)w16;' 'long l = 0; use(&l);' 'char cc = 0; return *ret(&cc);'; do n=$((n + 1)); printf '#include <stddef.h>\nvoid use(int *q) { (void)q; }\nint *ret(char *c) { return (int *)c; }\nint main(void) {\n  %s\n  return 0;\n}\n' "$body" > ipc$n.c; o=$("$CICILI" -fsyntax-only ipc$n.c 2>&1 | head -1); [ -n "$o" ] && echo "$o" || echo "ipc$n.c: builds"; done; printf 'int *ret2(char *c) { return c; }\nint main(void) { return 0; }\n' > ipret.c; "$CICILI" -fsyntax-only ipret.c 2>&1 | head -1)" "ipc1.c:5: error: incompatible pointer types initializing 'int *' with an expression of type 'char *' [-Wincompatible-pointer-types]
ipc2.c:5: warning: initializing 'unsigned char *' with an expression of type 'char *' converts between pointers to integer types where one is of the unique plain 'char' type and the other is not [-Wpointer-sign]
ipc3.c:5: warning: initializing 'unsigned int *' with an expression of type 'int *' converts between pointers to integer types with different sign [-Wpointer-sign]
ipc4.c:5: warning: initializing 'char *' with an expression of type 'const char *' discards qualifiers [-Wincompatible-pointer-types-discards-qualifiers]
ipc5.c:5: warning: initializing 'const char **' with an expression of type 'char **' discards qualifiers in nested pointer types [-Wincompatible-pointer-types-discards-qualifiers]
ipc6.c:5: error: incompatible pointer types initializing 'unsigned int **' with an expression of type 'int **' [-Wincompatible-pointer-types]
ipc7.c: builds
ipc8.c:5: error: incompatible pointer types initializing 'int *' with an expression of type 'char[4]' [-Wincompatible-pointer-types]
ipc9.c:5: error: incompatible function pointer types initializing 'void (*)(void)' with an expression of type 'int (*)(int)' [-Wincompatible-function-pointer-types]
ipc10.c:5: error: incompatible pointer types initializing 'struct B *' with an expression of type 'struct A *' [-Wincompatible-pointer-types]
ipc11.c:5: error: incompatible pointer types initializing 'long *' with an expression of type 'int *' [-Wincompatible-pointer-types]
ipc12.c:5: error: incompatible pointer types assigning to 'char *' from 'int *' [-Wincompatible-pointer-types]
ipc13.c:5: error: incompatible pointer types initializing 'int (*)[4]' with an expression of type 'int (*)[3]' [-Wincompatible-pointer-types]
ipc14.c: builds
ipc15.c: builds
ipc16.c:5: error: incompatible pointer types passing 'long *' to parameter of type 'int *' [-Wincompatible-pointer-types]
ipc17.c: builds
ipret.c:1: error: incompatible pointer types returning 'char *' from a function with result type 'int *' [-Wincompatible-pointer-types]"
# C++: A NAME OF THE FILE SCOPE DECLARED AGAIN AS ANOTHER KIND OF SYMBOL IS REFUSED (1.6.24; cpp_kind_clashes/1), in
# clang++'s words: an object and a function, an enumerator, a typedef, an `extern "C"' block's object, a function template;
# a namespace's name, a class's tag, two overloads and an object declared again build
check "C++: a name of the file scope declared again as another kind of symbol is refused in clang++'s words, and what C++ takes builds (1.6.24)" "$(n=0; for pair in 'int t(void);|int t;' 'enum { u = 1 };|int u(void);' 'typedef int w;|int w(void);' 'extern "C" { int c1; }|int c1(int);' 'template <class T> T tp(T x) { return x; }|int tp;' 'int v;|typedef int v;' 'namespace a { int t2; }|int t2();' 'struct s3 { int m; };|int s3(int);' 'int o(int);|double o(double);' 'int x9;|extern int x9;'; do n=$((n + 1)); printf '%s\n%s\nint main() { return 0; }\n' "${pair%%|*}" "${pair#*|}" > kind$n.cpp; o=$("$ROOT/bin/cicilang++" -std=c++17 -c kind$n.cpp -o kind$n.o 2>&1 | head -1); [ -n "$o" ] && echo "$o" || echo "kind$n.cpp: builds"; done)" "kind1.cpp:2: error: redefinition of 't' as different kind of symbol
kind2.cpp:2: error: redefinition of 'u' as different kind of symbol
kind3.cpp:2: error: redefinition of 'w' as different kind of symbol
kind4.cpp:2: error: redefinition of 'c1' as different kind of symbol
kind5.cpp:2: error: redefinition of 'tp' as different kind of symbol
kind6.cpp:2: error: redefinition of 'v' as different kind of symbol
kind7.cpp: builds
kind8.cpp: builds
kind9.cpp: builds
kind10.cpp: builds"
check "C++: a name of the file scope or of a namespace declared again as another kind of symbol, through the program's own header and through two blocks of a namespace, in clang++'s words (1.6.28; [basic.scope.declarative]/4, [namespace.def]/2): each built -- after what C++ takes, first: a pair in two namespaces, a struct's tag and an object, a header's declaration and the file's definition" "$(printf 'int t(void);\n' > kind1.h; printf 'int t;\n' > kind2.h; printf 'struct q { int a; };\n' > kind3.h; printf 'int u(int);\n' > kind4.h; printf '#include "kind1.h"\n' > kind5.h; printf 'extern "C" { int t(void); }\n' > kind6.h; n=0; for src in 'namespace n { int t; }
namespace m { int t(); }
int main() { return 0; }' '#include "kind3.h"
int q;
int main() { return 0; }' '#include "kind4.h"
int u(int a) { return a; }
int main() { return u(0); }' '#include "kind1.h"
int t;
int main() { return 0; }' '#include "kind2.h"
int t(void);
int main() { return 0; }' 'namespace n { int t(); }
namespace n { int t; }
int main() { return 0; }' 'namespace n { int t; }
namespace n { int t(); }
int main() { return 0; }' 'namespace n { int t; int t(); }
int main() { return 0; }' 'namespace n { namespace in { int t; } int t(); }
int main() { return 0; }' 'namespace n { enum E { t }; }
namespace n { int t(); }
int main() { return 0; }' '#include "kind5.h"
int t;
int main() { return 0; }' '#include "kind6.h"
int t;
int main() { return 0; }'; do n=$((n + 1)); printf "$src\n" > kind$n.cpp; "$ROOT/bin/cicilang++" -c kind$n.cpp -o kind$n.o 2>&1 | head -1; done)" "kind4.cpp:2: error: redefinition of 't' as different kind of symbol
kind5.cpp:2: error: redefinition of 't' as different kind of symbol
kind6.cpp:2: error: redefinition of 't' as different kind of symbol
kind7.cpp:2: error: redefinition of 't' as different kind of symbol
kind8.cpp:1: error: redefinition of 't' as different kind of symbol
kind10.cpp:2: error: redefinition of 't' as different kind of symbol
kind11.cpp:2: error: redefinition of 't' as different kind of symbol
kind12.cpp:2: error: redefinition of 't' as different kind of symbol"
# C: A LIBRARY FUNCTION THAT NOTHING DECLARES HAS CLANG'S WORDS AND ITS NOTE OF THE HEADER (1.6.24; dr_lib_fn/3), the
# type as clang 23 spells it; a name that clang does not know so has a call's words
check "C: a library function that nothing declares is refused in clang's words, with the header in a note (1.6.24)" "$(n=0; for c in 'printf("x")' 'exit(0)' 'double d = sqrt(2.0); (void)d' 'puts("x")'; do n=$((n + 1)); printf 'int main(void) {\n  %s;\n  return 0;\n}\n' "$c" > lib$n.c; "$CICILI" -fsyntax-only lib$n.c 2>&1 | grep -v '^cicilang:'; done)" "lib1.c:2: error: call to undeclared library function 'printf' with type 'int (const char *, ...)'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
lib1.c:2: note: include the header <stdio.h> or explicitly provide a declaration for 'printf'
lib2.c:2: error: call to undeclared library function 'exit' with type 'void (int) __attribute__((noreturn))'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
lib2.c:2: note: include the header <stdlib.h> or explicitly provide a declaration for 'exit'
lib3.c:2: error: call to undeclared library function 'sqrt' with type 'double (double)'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
lib3.c:2: note: include the header <math.h> or explicitly provide a declaration for 'sqrt'
lib4.c:2: error: call to undeclared function 'puts'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]"
# C: A TYPE THAT A TYPEDEF NAMES HAS CLANG'S `(aka ...)' (1.6.24; ir_type_aka/2, dr_aka_close/2) where the words are clang's:
# a void value, a const place, a pointer of an incompatible type and a pointer for an integer; a struct with no tag is its
# typedef's name, and a typedef of a struct `'S' (aka 'struct S')'
check "C: a type that a typedef names has clang's (aka ...) where the words are clang's: a void value, a const place, the conversions of an integer and a pointer (1.6.24)" "$(n=0; for body in 'J j = f();' 'S s = f();' 'P p = f();' 'str q = f();' 'IP ip = f();' 'I *ip2 = f();' 'size_t n = f();' 'int8_t e = f();' 'const I ci = f();' 'const I c = 1; c = 2;' 'I *p = 0; char *c = 0; p = c;' 'I k; I *p = &k; long n2; n2 = p;'; do n=$((n + 1)); printf '#include <stddef.h>\n#include <stdint.h>\ntypedef int I;\ntypedef I J;\ntypedef struct S S;\nstruct S { int a; };\ntypedef struct { int b; } P;\ntypedef const char *str;\ntypedef I *IP;\nvoid f(void);\n%s\n  %s\n  return 0;\n}\n' 'int main(void) {' "$body" > aka$n.c; o=$("$CICILI" -std=c17 -fsyntax-only aka$n.c 2>&1 | grep -m1 'error:' | sed 's/^\(aka[0-9]*\.c:[0-9]*\):[0-9]*:/\1:/; s/ \[-W[a-z-]*\]$//'); [ -n "$o" ] && echo "$o" || echo "aka$n.c: builds"; done)" "aka1.c:12: error: initializing 'J' (aka 'int') with an expression of incompatible type 'void'
aka2.c:12: error: initializing 'S' (aka 'struct S') with an expression of incompatible type 'void'
aka3.c:12: error: initializing 'P' with an expression of incompatible type 'void'
aka4.c:12: error: initializing 'str' (aka 'const char *') with an expression of incompatible type 'void'
aka5.c:12: error: initializing 'IP' (aka 'int *') with an expression of incompatible type 'void'
aka6.c:12: error: initializing 'I *' (aka 'int *') with an expression of incompatible type 'void'
aka7.c:12: error: initializing 'size_t' (aka 'unsigned long') with an expression of incompatible type 'void'
aka8.c:12: error: initializing 'int8_t' (aka 'signed char') with an expression of incompatible type 'void'
aka9.c:12: error: initializing 'const I' (aka 'const int') with an expression of incompatible type 'void'
aka10.c:12: error: cannot assign to variable 'c' with const-qualified type 'const I' (aka 'const int')
aka11.c:12: error: incompatible pointer types assigning to 'I *' (aka 'int *') from 'char *'
aka12.c:12: error: incompatible pointer to integer conversion assigning to 'long' from 'I *' (aka 'int *')"
# ... AND IN C++, a typedef's and an alias's, a class's alias `'TC' (aka 'C')', a reference to const by its own type
check "C++: a type that a typedef or an alias names has clang++'s (aka ...) in a void value's and a const place's words (1.6.24)" "$(n=0; for body in 'I i = f();' 'U u = f();' 'TC t = f();' 'const I c = 1; c = 2;' 'I x = 0; const I &r = x; r = 2;'; do n=$((n + 1)); printf 'typedef int I;\nusing U = long;\nstruct C {};\ntypedef C TC;\nvoid f();\n%s\n  %s\n  return 0;\n}\n' 'int main() {' "$body" > akp$n.cpp; o=$("$ROOT/bin/cicilang++" -std=c++17 -c akp$n.cpp -o akp$n.o 2>&1 | grep -m1 'error:' | sed 's/^\(akp[0-9]*\.cpp:[0-9]*\):[0-9]*:/\1:/; s/ \[-W[a-z-]*\]$//'); [ -n "$o" ] && echo "$o" || echo "akp$n.cpp: builds"; done)" "akp1.cpp:7: error: cannot initialize a variable of type 'I' (aka 'int') with an rvalue of type 'void'
akp2.cpp:7: error: cannot initialize a variable of type 'U' (aka 'long') with an rvalue of type 'void'
akp3.cpp:7: error: no viable conversion from 'void' to 'TC' (aka 'C')
akp4.cpp:7: error: cannot assign to variable 'c' with const-qualified type 'const I' (aka 'const int')
akp5.cpp:7: error: cannot assign to variable 'r' with const-qualified type 'const I &' (aka 'const int &')"
# C: AN OBJECT OF THE FILE SCOPE DECLARED AGAIN WITH ANOTHER TYPE (1.6.24; C17 6.7/4; ccl_redef_obj_type/8) is clang's
# `redefinition of 'x' with a different type', `redeclaration of' for a later `extern': another integer, an array of
# another bound, another pointee, another qualifier, a pointer's own, each spelled; an array's bound left out and a function's prototype
# left out build, and so does the same type
check "C: an object of the file scope declared again with another type is refused in clang's words, and the compatible ones build (1.6.24)" "$(n=0; for pair in 'int x;|long x;' 'extern int x;|long x;' 'int x = 1;|long x;' 'typedef int I; I x;|long x;' 'int x;|unsigned x;' 'int x[2];|int x[3];' 'int *x;|char *x;' 'extern int x;|extern long x;' 'int x[3] = {1, 2, 3};|extern int x[2];' 'const int x;|int x;' 'volatile int x;|int x;' 'int *const x;|int *x;' 'int *const a[2];|int *a[2];' 'char *x;|unsigned char *x;' 'int *volatile x;|char *x;' 'int *restrict x;|char *x;' 'int x[];|int x[3];' 'extern int x[];|int x[3];' 'int x;|int x;' 'int (*x)(int);|int (*x)();' 'char *const x = 0;|extern char *const x;'; do n=$((n + 1)); printf '%s\n%s\nint main(void) { return 0; }\n' "${pair%%|*}" "${pair#*|}" > rdo$n.c; o=$("$CICILI" -std=c17 -fsyntax-only rdo$n.c 2>&1 | grep -m1 'error:' | sed 's/^\(rdo[0-9]*\.c:[0-9]*\):[0-9]*:/\1:/; s/ \[-W[a-z-]*\]$//'); [ -n "$o" ] && echo "$o" || echo "rdo$n.c: builds"; done)" "rdo1.c:2: error: redefinition of 'x' with a different type: 'long' vs 'int'
rdo2.c:2: error: redefinition of 'x' with a different type: 'long' vs 'int'
rdo3.c:2: error: redefinition of 'x' with a different type: 'long' vs 'int'
rdo4.c:2: error: redefinition of 'x' with a different type: 'long' vs 'I' (aka 'int')
rdo5.c:2: error: redefinition of 'x' with a different type: 'unsigned int' vs 'int'
rdo6.c:2: error: redefinition of 'x' with a different type: 'int[3]' vs 'int[2]'
rdo7.c:2: error: redefinition of 'x' with a different type: 'char *' vs 'int *'
rdo8.c:2: error: redeclaration of 'x' with a different type: 'long' vs 'int'
rdo9.c:2: error: redeclaration of 'x' with a different type: 'int[2]' vs 'int[3]'
rdo10.c:2: error: redefinition of 'x' with a different type: 'int' vs 'const int'
rdo11.c:2: error: redefinition of 'x' with a different type: 'int' vs 'volatile int'
rdo12.c:2: error: redefinition of 'x' with a different type: 'int *' vs 'int *const'
rdo13.c:2: error: redefinition of 'a' with a different type: 'int *[2]' vs 'int *const[2]'
rdo14.c:2: error: redefinition of 'x' with a different type: 'unsigned char *' vs 'char *'
rdo15.c:2: error: redefinition of 'x' with a different type: 'char *' vs 'int *volatile'
rdo16.c:2: error: redefinition of 'x' with a different type: 'char *' vs 'int *restrict'
rdo17.c: builds
rdo18.c: builds
rdo19.c: builds
rdo20.c: builds
rdo21.c: builds"
# C++: A CONST MEMBER FUNCTION'S WRITE OF A MEMBER (1.6.24; [class.this]/1, [dcl.stc]/9; cpp_const_assign/2): the member,
# a compound assignment, a step, an element, a member of it, through `this', a base's; a `mutable' member, a write through
# a pointer member or a reference member, a static member and a non-const member function's writes build; a const member
# is refused in any member function
check "C++: a const member function's write of a member is refused in clang++'s words, a mutable one's, a pointer's and a reference's build (1.6.24)" "$(n=0; for body in 'void C::g() const { m = 1; } void C::h() {}' 'void C::g() const { m += 1; } void C::h() {}' 'void C::g() const { ++m; } void C::h() {}' 'void C::g() const { m++; } void C::h() {}' 'void C::g() const { a[1] = 1; } void C::h() {}' 'void C::g() const { s.q = 1; } void C::h() {}' 'void C::g() const { this->m = 1; } void C::h() {}' 'void C::g() const { bm = 1; } void C::h() {}' 'void C::g() const { k = 1; bk = 2; *p = 3; r = 4; st = 5; } void C::h() { m = 1; a[0] = 2; s.q = 3; bm = 4; }' 'void C::h() { cm = 1; } void C::g() const {}' 'void C::g() const { cm = 1; } void C::h() {}'; do n=$((n + 1)); printf 'struct P { int q; };\nstruct B { int bm = 0; mutable int bk = 0; };\nstruct C : B { int m = 0; mutable int k = 0; int a[2] = {0, 0}; P s{0}; int *p = nullptr; int &r; static int st; const int cm = 0;\n  C(int &x) : r(x) {}\n  void g() const;\n  void h();\n};\nint C::st = 0;\n%s\nint main() { int x = 0; C c(x); c.g(); c.h(); return 0; }\n' "$body" > cmf$n.cpp; o=$("$ROOT/bin/cicilang++" -std=c++17 -c cmf$n.cpp -o cmf$n.o 2>&1 | grep -m1 'error:' | sed 's/^\(cmf[0-9]*\.cpp:[0-9]*\):[0-9]*:/\1:/; s/ \[-W[a-z-]*\]$//'); [ -n "$o" ] && echo "$o" || echo "cmf$n.cpp: builds"; done)" "cmf1.cpp:9: error: cannot assign to non-static data member within const member function 'g'
cmf2.cpp:9: error: cannot assign to non-static data member within const member function 'g'
cmf3.cpp:9: error: cannot assign to non-static data member within const member function 'g'
cmf4.cpp:9: error: cannot assign to non-static data member within const member function 'g'
cmf5.cpp:9: error: cannot assign to non-static data member within const member function 'g'
cmf6.cpp:9: error: cannot assign to non-static data member within const member function 'g'
cmf7.cpp:9: error: cannot assign to non-static data member within const member function 'g'
cmf8.cpp:9: error: cannot assign to non-static data member within const member function 'g'
cmf9.cpp: builds
cmf10.cpp:9: error: cannot assign to non-static data member 'cm' with const-qualified type 'const int'
cmf11.cpp:9: error: cannot assign to non-static data member 'cm' with const-qualified type 'const int'"
# C++: A CONSTEXPR POINTER IS A CONST POINTER (1.6.24; [dcl.constexpr]/10; ccl_constexpr_fold/2): the const that came
# with the marker is the pointer's, an array's elements' and a pointer to a function's; it was the pointee's, and an
# assignment built
check "C++: a constexpr pointer is a const pointer, its elements' too, refused in clang++'s words where it is assigned (1.6.24)" "$(n=0; for body in 'constexpr const char *m = "x"; int main() { m = "y"; return 0; }' 'int g; constexpr int *p = nullptr; int main() { p = &g; return 0; }' 'constexpr const char *ns[] = {"a", "bc"}; int main() { ns[0] = "z"; return 0; }' 'constexpr int (*fp)(int) = nullptr; int h(int); int main() { fp = h; return 0; }' 'constexpr const char *m = "x"; int main() { const char *q = m; return q[0] == 120 ? 0 : 1; }'; do n=$((n + 1)); printf '%s\n' "$body" > cxp$n.cpp; o=$("$ROOT/bin/cicilang++" -std=c++17 -c cxp$n.cpp -o cxp$n.o 2>&1 | grep -m1 'error:' | sed 's/^\(cxp[0-9]*\.cpp:[0-9]*\):[0-9]*:/\1:/; s/ \[-W[a-z-]*\]$//'); [ -n "$o" ] && echo "$o" || echo "cxp$n.cpp: builds"; done)" "cxp1.cpp:1: error: cannot assign to variable 'm' with const-qualified type 'const char *const'
cxp2.cpp:1: error: cannot assign to variable 'p' with const-qualified type 'int *const'
cxp3.cpp:1: error: cannot assign to variable 'ns' with const-qualified type 'const char *const[2]'
cxp4.cpp:1: error: cannot assign to variable 'fp' with const-qualified type 'int (*const)(int)'
cxp5.cpp: builds"
# C++: AN INTEGER AND A POINTER DO NOT CONVERT IMPLICITLY (1.6.24; [conv.ptr]/1; cpp_int_ptr_check/3), in the program's own
# assignments and scalar initializers, in clang++'s words: a pointer, an array, a function or a string literal for an
# integer, an integer, a bool or an enumerator for a pointer, an lvalue's address named; a bool from a pointer, a literal 0,
# nullptr, NULL, a cast and a difference build
check "C++: an integer and a pointer do not convert implicitly at an assignment or an initializer, in clang++'s words, and what C++ takes builds (1.6.24)" "$(n=0; for body in 'long n; n = q; (void)n;' 'long n = q; (void)n;' 'int *p; p = 5; (void)p;' 'int *p = 5; (void)p;' 'char c[2]; long n; n = c; (void)n;' 'int *p; p = x; (void)p;' 'long n; n = f; (void)n;' 'long n = "abc"; (void)n;' 'int *p = false; (void)p;' 'enum E { E0 }; E e = E0; int *p; p = e; (void)p;' 'bool b; b = q; int *p; p = 0; p = nullptr; p = NULL; int *p2 = 0L; long n; n = (long)q; n = q - q; (void)b; (void)p; (void)p2; (void)n;'; do n=$((n + 1)); printf '#include <cstddef>\nint f();\nint main() {\n  int x = 1; int *q = &x;\n  %s\n  return 0;\n}\n' "$body" > ipc$n.cpp; o=$("$ROOT/bin/cicilang++" -std=c++17 -c ipc$n.cpp -o ipc$n.o 2>&1 | grep -m1 'error:' | sed 's/^\(ipc[0-9]*\.cpp:[0-9]*\):[0-9]*:/\1:/; s/ \[-W[a-z-]*\]$//'); [ -n "$o" ] && echo "$o" || echo "ipc$n.cpp: builds"; done)" "ipc1.cpp:5: error: incompatible pointer to integer conversion assigning to 'long' from 'int *'
ipc2.cpp:5: error: cannot initialize a variable of type 'long' with an lvalue of type 'int *'
ipc3.cpp:5: error: incompatible integer to pointer conversion assigning to 'int *' from 'int'
ipc4.cpp:5: error: cannot initialize a variable of type 'int *' with an rvalue of type 'int'
ipc5.cpp:5: error: assigning to 'long' from incompatible type 'char[2]'
ipc6.cpp:5: error: incompatible integer to pointer conversion assigning to 'int *' from 'int'; take the address with &
ipc7.cpp:5: error: assigning to 'long' from incompatible type 'int ()'
ipc8.cpp:5: error: cannot initialize a variable of type 'long' with an lvalue of type 'const char[4]'
ipc9.cpp:5: error: cannot initialize a variable of type 'int *' with an rvalue of type 'bool'
ipc10.cpp:5: error: incompatible integer to pointer conversion assigning to 'int *' from 'E'
ipc11.cpp: builds"
# C++: A SECOND DEFINITION AT FILE SCOPE (1.6.24; [basic.def.odr]/1; cpp_redef_walk/3), in clang++'s words: a function of
# one list of adjusted parameter types, an object defined twice, one declared again with another type, a class, a union,
# an enumeration and a scoped one with two bodies; what C++ takes builds -- a declaration and its definition, overloads,
# an object's `extern' declaration
check "C++: a second definition at file scope is refused in clang++'s words, and declarations and overloads build (1.6.24)" "$(n=0; for pair in 'int f() { return 1; }|int f() { return 2; }' 'int x = 1;|int x = 2;' 'int x;|int x;' 'int x;|long x;' 'static int f() { return 1; }|int f() { return 2; }' 'inline int f() { return 1; }|inline int f() { return 1; }' 'typedef int I;|int f(I a) { return a; } int f(int b) { return b; }' 'int x[2];|int x[3];' 'extern "C" { int g() { return 1; } }|int g() { return 2; }' 'struct S { int m; };|struct S { int m; };' 'const int c = 1;|const int c = 2;' 'int f(int *a) { return 1; }|int f(int a[]) { return 2; }' 'int f(const int a) { return a; }|int f(int a) { return a; }' 'enum E { A };|enum E { B };' 'extern int x;|extern long x;' 'int f(signed a) { return 1; }|int f(int a) { return 2; }' 'int f(int (*g)(int)) { return 1; }|int f(int g(int)) { return 2; }' 'inline int v = 1;|inline int v = 1;' 'enum class E2 { A };|enum class E2 { A };' 'extern int x;|int x;' 'int f(int a) { return a; }|int f(long a) { return 1; }' 'int f();|int f() { return 1; }' 'struct S;|struct S { int m; };' 'int f(int *const *a) { return 1; }|int f(int **a) { return 2; }' 'int f(int &a) { return 1; }|int f(const int &a) { return 2; }' 'signed x;|extern int x;'; do n=$((n + 1)); printf '%s\n%s\nint main() { return 0; }\n' "${pair%%|*}" "${pair#*|}" > rdf$n.cpp; o=$("$ROOT/bin/cicilang++" -std=c++17 -c rdf$n.cpp -o rdf$n.o 2>&1 | grep -m1 'error:' | sed 's/^\(rdf[0-9]*\.cpp:[0-9]*\):[0-9]*:/\1:/; s/ \[-W[a-z-]*\]$//'); [ -n "$o" ] && echo "$o" || echo "rdf$n.cpp: builds"; done)" "rdf1.cpp:2: error: redefinition of 'f'
rdf2.cpp:2: error: redefinition of 'x'
rdf3.cpp:2: error: redefinition of 'x'
rdf4.cpp:2: error: redefinition of 'x' with a different type: 'long' vs 'int'
rdf5.cpp:2: error: redefinition of 'f'
rdf6.cpp:2: error: redefinition of 'f'
rdf7.cpp:2: error: redefinition of 'f'
rdf8.cpp:2: error: redefinition of 'x' with a different type: 'int[3]' vs 'int[2]'
rdf9.cpp:2: error: redefinition of 'g'
rdf10.cpp:2: error: redefinition of 'S'
rdf11.cpp:2: error: redefinition of 'c'
rdf12.cpp:2: error: redefinition of 'f'
rdf13.cpp:2: error: redefinition of 'f'
rdf14.cpp:2: error: redefinition of 'E'
rdf15.cpp:2: error: redeclaration of 'x' with a different type: 'long' vs 'int'
rdf16.cpp:2: error: redefinition of 'f'
rdf17.cpp:2: error: redefinition of 'f'
rdf18.cpp:2: error: redefinition of 'v'
rdf19.cpp:2: error: redefinition of 'E2'
rdf20.cpp: builds
rdf21.cpp: builds
rdf22.cpp: builds
rdf23.cpp: builds
rdf24.cpp: builds
rdf25.cpp: builds
rdf26.cpp: builds"
# C++: A RETURN'S INTEGER AND POINTER (1.6.25; cpp_return_int_ptr/1): the return object's words, an lvalue's or an rvalue's;
# a literal 0, nullptr, a cast, an auto result and a bool result build
check "C++: a return of a pointer for an integer result, or of an integer for a pointer, is refused in clang++'s words (1.6.25)" "$(n=0; for body in 'long f1(int *q) { return q; }' 'int *f2(int x) { return x; }' 'int *f3() { return 0; }' 'int *f4() { return nullptr; }' 'long f5(int *q) { return (long)q; }' 'auto f6(int *q) { return q; }' 'bool f8(int *q) { return q; }' 'long f9(char *s) { return "ab"; }' 'struct S { long v; long get(int *q) const { return q; } };'; do n=$((n + 1)); printf '%s\nint main() { return 0; }\n' "$body" > rti$n.cpp; o=$("$ROOT/bin/cicilang++" -std=c++17 -c rti$n.cpp -o x$n.o 2>&1 | grep -m1 'error:' | sed 's/^\(rti[0-9]*\.cpp:[0-9]*\):[0-9]*:/\1:/; s/ \[-W[a-z-]*\]$//'); [ -n "$o" ] && echo "$o" || echo "rti$n.cpp: builds"; done)" "rti1.cpp:1: error: cannot initialize return object of type 'long' with an lvalue of type 'int *'
rti2.cpp:1: error: cannot initialize return object of type 'int *' with an lvalue of type 'int'
rti3.cpp: builds
rti4.cpp: builds
rti5.cpp: builds
rti6.cpp: builds
rti7.cpp: builds
rti8.cpp:1: error: cannot initialize return object of type 'long' with an lvalue of type 'const char[3]'
rti9.cpp:1: error: cannot initialize return object of type 'long' with an lvalue of type 'int *'"
# C: A JUMP INTO A CLEANUP'S SCOPE (1.6.25; ck_jump_bypass/3, ck_switch_defers/2): a forward goto past the cleanup's
# variable and a case label after it, a nested block's too, in clang's words at the goto's and the label's lines; a jump
# out of the scope and C's jump past a plain initialization build
check "C: a jump into a cleanup's scope is refused in clang's words, a goto's and a case label's, and what C takes builds (1.6.25)" "$(n=0; for body in 'if (argc > 5) goto in; { int s __attribute__((cleanup(fr))) = 4; in: return s; }' 'switch (argc) { case 1: { int s __attribute__((cleanup(fr))) = 4; (void)s; case 2: return 0; } } return 1;' 'switch (argc) { case 1: { int s __attribute__((cleanup(fr))) = 4; (void)s; return 2; } case 2: return 0; } return 1;' 'if (argc > 5) goto out; { int s __attribute__((cleanup(fr))) = 4; if (s > argc) goto out; } out: return 0;' 'if (argc > 5) goto in; { int k = 4; in: return k; }'; do n=$((n + 1)); printf 'static void fr(int *p) { (void)p; }\nint main(int argc, char **argv) {\n  (void)argv;\n  %s\n}\n' "$body" > jcl$n.c; o=$("$CICILI" -std=c17 -fsyntax-only jcl$n.c  2>&1 | grep -m1 'error:' | sed 's/^\(jcl[0-9]*\.c:[0-9]*\):[0-9]*:/\1:/; s/ \[-W[a-z-]*\]$//'); [ -n "$o" ] && echo "$o" || echo "jcl$n.c: builds"; done)" "jcl1.c:4: error: cannot jump from this goto statement to its label
jcl2.c:4: error: cannot jump from switch statement to this case label
jcl3.c: builds
jcl4.c: builds
jcl5.c: builds"
# C++: A JUMP PAST A LOCAL WITH A DESTRUCTOR OR AN INITIALIZER ([stmt.dcl]/3; 1.6.25): a forward goto and a case label,
# clang++'s words; a local with no initializer, a jump out of its scope and a backward goto build
check "C++: a jump past a local's destructor or its initialization is refused in clang++'s words, and a jump out or back builds (1.6.25)" "$(n=0; for body in 'if (argc > 5) goto in; { D d; in: return 0; }' 'switch (argc) { case 1: { D d; case 2: return 0; } } return 1;' 'if (argc > 5) goto in; { int x = 1; in: return x; }' 'switch (argc) { case 1: int x = 1; (void)x; case 2: return 0; } return 1;' 'if (argc > 5) goto out; { D d; if (argc > 6) goto out; } out: return 0;' 'switch (argc) { case 1: { D d; return 1; } case 2: return 0; } return 1;' 'if (argc > 5) goto in; int y; { int x; in: x = 2; y = x; return y; }' 'int n = 0; again: int k = n + 1; n = k; if (n < 3) goto again; return n;'; do n=$((n + 1)); printf 'struct D { ~D() {} };\nint main(int argc, char **) {\n  %s\n}\n' "$body" > jcp$n.cpp; o=$("$ROOT/bin/cicilang++" -std=c++17 -c jcp$n.cpp -o x$n.o 2>&1 | grep -m1 'error:' | sed 's/^\(jcp[0-9]*\.cpp:[0-9]*\):[0-9]*:/\1:/; s/ \[-W[a-z-]*\]$//'); [ -n "$o" ] && echo "$o" || echo "jcp$n.cpp: builds"; done)" "jcp1.cpp:3: error: cannot jump from this goto statement to its label
jcp2.cpp:3: error: cannot jump from switch statement to this case label
jcp3.cpp:3: error: cannot jump from this goto statement to its label
jcp4.cpp:3: error: cannot jump from switch statement to this case label
jcp5.cpp: builds
jcp6.cpp: builds
jcp7.cpp: builds
jcp8.cpp: builds"
# C: A BLOCK'S `extern' DECLARATION (1.6.25; ccl_redef_block_externs/4): of another type than the file's object, or
# than another block's, clang's words, a later file-scope declaration held to it; the same type and a bound builds
check "C: a block's extern declaration of another type than its object's is refused in clang's words, and the same type builds (1.6.25)" "$(n=0; for pair in 'long x;|void f(void) { extern int x; (void)x; }' 'void f(void) { extern long x; (void)x; }|int x;' 'int x;|void f(void) { extern int x; (void)x; }' 'void f(void) { extern int x; (void)x; }|void g(void) { extern long x; (void)x; }' 'int x;|void f(void) { { extern long x; (void)x; } }' 'int x;|void f(void) { long x = 1; { extern long x; (void)x; } }' 'static int x;|void f(void) { extern int x; (void)x; }' 'int a[];|void f(void) { extern int a[3]; (void)a; }'; do n=$((n + 1)); printf '%s\n%s\nint main(void) { return 0; }\n' "${pair%%|*}" "${pair#*|}" > bex$n.c; o=$("$CICILI" -std=c17 -fsyntax-only bex$n.c  2>&1 | grep -m1 'error:' | sed 's/^\(bex[0-9]*\.c:[0-9]*\):[0-9]*:/\1:/; s/ \[-W[a-z-]*\]$//'); [ -n "$o" ] && echo "$o" || echo "bex$n.c: builds"; done)" "bex1.c:2: error: redeclaration of 'x' with a different type: 'int' vs 'long'
bex2.c:2: error: redefinition of 'x' with a different type: 'int' vs 'long'
bex3.c: builds
bex4.c:2: error: redeclaration of 'x' with a different type: 'long' vs 'int'
bex5.c:2: error: redeclaration of 'x' with a different type: 'long' vs 'int'
bex6.c:2: error: redeclaration of 'x' with a different type: 'long' vs 'int'
bex7.c: builds
bex8.c: builds"
# C: THE LANGUAGE'S OWN `defer' KEEPS THE DEFER RULE'S WORDS (1.6.25): clang knows no such form, and its words are the rule's,
# a goto's and a case label's
check "C: a jump over the language's own defer keeps the defer rule's words, a goto's and a case label's (1.6.25)" "$(n=0; for body in 'if (argc > 5) goto in; { char *s = malloc(4); defer(s) { free(s); } in: return 0; }' 'switch (argc) { case 1: { char *s = malloc(4); defer(s) { free(s); } case 2: return 0; } } return 1;'; do n=$((n + 1)); printf '#include <stdlib.h>\nint main(int argc, char **argv) {\n  (void)argv;\n  %s\n}\n' "$body" > jdf$n.c; o=$("$CICILI" -std=c17 -fsyntax-only jdf$n.c 2>&1 | grep -m1 'error:'); [ -n "$o" ] && echo "$o" || echo "jdf$n.c: builds"; done)" "jdf1.c:4: error: goto over a defer (or a local with a destructor) to label 'in' in goto(in) (function main)
jdf2.c:4: error: goto over a defer (or a local with a destructor) to label 'case 2' in case(int(2),return(4,int(0))) (function main)"
# C: A K&R DEFINITION (1.6.25; ccl_knr_check/3): at C23, which removed it, clang's `unknown type name 'a''; before C23
# a name of its list that no declaration follows, clang's implicit int words; a list whose names each are declared builds
check "C: a K&R definition is refused at C23 and a parameter of no declaration since C99, in clang's words (1.6.25)" "$(n=0; for std in c23 c17; do for body in 'int f(a) int a; { return a; }' 'int f(a, b) int a; char *b; { return a + (b != 0); }' 'int f(a) { return a; }' 'int f(a, b) int b; { return a + b; }'; do n=$((n + 1)); printf '%s\nint main(void) { return 0; }\n' "$body" > knr$n.c; o=$("$CICILI" -std=$std -fsyntax-only knr$n.c  2>&1 | grep -m1 'error:' | sed 's/^\(knr[0-9]*\.c:[0-9]*\):[0-9]*:/\1:/; s/ \[-W[a-z-]*\]$//'); [ -n "$o" ] && echo "$o" || echo "knr$n.c: builds"; done; done)" "knr1.c:1: error: unknown type name 'a'
knr2.c:1: error: unknown type name 'a'
knr3.c:1: error: unknown type name 'a'
knr4.c:1: error: unknown type name 'a'
knr5.c: builds
knr6.c: builds
knr7.c:1: error: parameter 'a' was not declared, defaults to 'int'; ISO C99 and later do not support implicit int
knr8.c:1: error: parameter 'a' was not declared, defaults to 'int'; ISO C99 and later do not support implicit int"
# C: A CALL OF A FUNCTION MARKED UNAVAILABLE (1.6.25; ccl_unavailable_note/2, ir_unavailable_call/1): clang's words, its
# message, and the note of the declaration, a use of its name too, C23's bracketed spelling of clang's too; GCC's warning attribute and an unavailable function never
# used build
check "C: a call of a function marked unavailable is refused in clang's words with its note, and what clang takes builds (1.6.25)" "$(n=0; for body in 'void g(void) __attribute__((unavailable));\nint main(void) {\n  g();\n  return 0;\n}' 'void h(void) __attribute__((unavailable("gone")));\nint main(void) {\n  h();\n  return 0;\n}' '__attribute__((unavailable("old"))) int q(int);\nint main(void) {\n  return q(1);\n}' 'void k(void) __attribute__((warning("careful")));\nvoid k(void) {}\nint main(void) {\n  k();\n  return 0;\n}' 'void m(void) __attribute__((noreturn, unavailable("x")));\nint main(void) { return 0; }' 'void g(void) __attribute__((unavailable));\nint main(void) {\n  void (*p)(void) = g;\n  return p != 0;\n}' 'void g(void) __attribute__((unavailable));\nvoid g(void) {}\nint main(void) { return 0; }' '[[clang::unavailable]] void g(void);\nint main(void) {\n  g();\n  return 0;\n}'; do n=$((n + 1)); printf "$body\n" > unav$n.c; o=$("$CICILI" -std=c23 -fsyntax-only unav$n.c 2>&1 | grep -E ': (error|note):' | sed 's/^\(unav[0-9]*\.c:[0-9]*\):[0-9]*:/\1:/'); [ -n "$o" ] && echo "$o" || echo "unav$n.c: builds"; done)" "unav1.c:3: error: 'g' is unavailable
unav1.c:1: note: 'g' has been explicitly marked unavailable here
unav2.c:3: error: 'h' is unavailable: gone
unav2.c:1: note: 'h' has been explicitly marked unavailable here
unav3.c:3: error: 'q' is unavailable: old
unav3.c:1: note: 'q' has been explicitly marked unavailable here
unav4.c: builds
unav5.c: builds
unav6.c:3: error: 'g' is unavailable
unav6.c:1: note: 'g' has been explicitly marked unavailable here
unav7.c: builds
unav8.c:3: error: 'g' is unavailable
unav8.c:1: note: 'g' has been explicitly marked unavailable here"
# C++: A FREE FUNCTION MARKED UNAVAILABLE (1.6.25; ir_unavailable_call/1 over a name that no overload keys): a call and a use
# of its name, in clang++'s words with the note; one never used builds
check "C++: a free function marked unavailable is refused in clang++'s words where it is called or named (1.6.25)" "$(n=0; for body in 'void g() __attribute__((unavailable("old")));\nint main() {\n  g();\n  return 0;\n}' '[[clang::unavailable]] int q(int);\nint main() {\n  int (*p)(int) = q;\n  return p != nullptr;\n}' 'void g() __attribute__((unavailable));\nvoid g() {}\nint main() { return 0; }'; do n=$((n + 1)); printf "$body\n" > unavp$n.cpp; o=$("$ROOT/bin/cicilang++" -std=c++17 -c unavp$n.cpp -o x$n.o 2>&1 | grep -E ': (error|note):' | sed 's/^\(unavp[0-9]*\.cpp:[0-9]*\):[0-9]*:/\1:/'); [ -n "$o" ] && echo "$o" || echo "unavp$n.cpp: builds"; done)" "unavp1.cpp:3: error: 'g' is unavailable: old
unavp1.cpp:1: note: 'g' has been explicitly marked unavailable here
unavp2.cpp:3: error: 'q' is unavailable
unavp2.cpp:1: note: 'q' has been explicitly marked unavailable here
unavp3.cpp: builds"
check "C++: a member function, a static one, an overload and a namespace's function marked unavailable, clang's and GCC's spellings, in clang++'s words with the note of the declaration (1.6.26): a member's mark after its declarator was dropped, and an overload's and a member's callee is the desugaring's name" "$(n=0; for src in 'struct S { int g() __attribute__((unavailable("gone"))); int h() { return 1; } };\nint main() { S s; return s.g(); }' 'struct S { static int k() __attribute__((__unavailable__("old"))); };\nint main() { return S::k(); }' 'struct B { [[clang::unavailable("x")]] int m() const; };\nint main() { const B b{}; return b.m(); }' 'int f(int) __attribute__((unavailable));\nint f(double d) { return (int)d; }\nint main() { return f(1); }' 'namespace n { int h() __attribute__((unavailable("no"))); }\nint main() { return n::h(); }'; do n=$((n + 1)); printf "$src\n" > unavpp$n.cpp; "$ROOT/bin/cicilang++" -c unavpp$n.cpp -o unavpp$n.o 2>&1 | head -1; done)" "unavpp1.cpp:2: error: 'g' is unavailable: gone
unavpp2.cpp:2: error: 'k' is unavailable: old
unavpp3.cpp:2: error: 'm' is unavailable: x
unavpp4.cpp:3: error: 'f' is unavailable
unavpp5.cpp:2: error: 'h' is unavailable: no"
# C: A FLEXIBLE ARRAY MEMBER GIVEN A LITERAL (1.6.25; ir_flex_count/2): its bytes and its terminator, `[4 x i8] c"abc\00"',
# as clang lays it; the run of test/c/run/flexinit.c cannot tell the terminator from the zero after it
check "C: a flexible array member given a literal holds its bytes and its terminator in the IR, as clang lays it (1.6.25)" "$(printf 'struct T { short k; char s[]; };\nstruct T w = {2, "abc"};\nint main(void) { return w.s[3]; }\n' > flx.c; "$CICILI" -emit-llvm -c flx.c && grep '^@w = ' flx.ll | grep -c '\[4 x i8\] c"abc\\00"')" "1"
# A VOID VALUE IS NO VALUE (1.6.14; C17 6.3.2.2/1): an initializer, an assignment, an argument, a return, an operand, a
# condition, a cast, an argument through an ellipsis, a member's item, a step, an indirection, an address, a subscript and
# a switch over one are refused in clang's words at the line, and so are the operands beside them that C refuses: a switch
# over a floating value, a pointer or a struct, a subscript of a double, of an int, an indirection of an int, a call's value
# assigned, stepped or its address taken, an atomic's compound with one, and two structs compared. Through 1.6.13 each void
# value went to LLVM's parser at no line of the program, `void type only allowed for function results', the forms beside
# were lowered as their conversions' integers or refused by name, and `h() = 4' ran
vv_pre='struct S { int m; }; void f(void) {} int g(int v) { return v; } int vf(int, ...); int h(void) { return 3; }\nint main(int argc, char **argv) { (void)argv; int z = 1, a[2] = { 1, 2 }; double d = 1.5; int *p = &z; struct S s = { 1 }; (void)a; (void)d; (void)p; (void)s; (void)argc;'
check "a void value where a value is taken, and the operands beside it, are refused in clang's words at the line (1.6.14)" "$(n=0; for body in 'int x = f(); (void)x;' 'z = f();' 'g(f());' 'return f();' 'z = f() + 1;' 'z = f() == 0;' 'z += f();' 'z = !f();' 'z = -f();' 'if (f()) z = 2;' 'z = f() ? 1 : 2;' 'z = f() && 1;' 'z = (int)f();' 'vf(1, f());' 'struct S t = { f() }; (void)t;' 'void w;' 'f()++;' 'z = *f();' 'int *q = &f(); (void)q;' 'z = a[f()];' 'switch (f()) { default: break; }' 'int x = z ? f() : 1; (void)x;' 'int *q = f(); (void)q;' 'struct S t = f(); (void)t;' 'switch (d) { default: break; }' 'switch (p) { default: break; }' 'switch (s) { default: break; }' 'z = a[d];' 'z = z[0];' 'z = *z;' 'h() = 4;' 'h()++;' 'int *q = &h(); (void)q;' '_Atomic int at = 0; at += f();' 'z = s == s;'; do n=$((n + 1)); printf '%b\n    %s\n    return 0; }\n' "$vv_pre" "$body" > vv$n.c; "$CICILI" -std=c17 -fsyntax-only vv$n.c 2>&1 | head -1; done)" "vv1.c:3: error: initializing 'int' with an expression of incompatible type 'void'
vv2.c:3: error: assigning to 'int' from incompatible type 'void'
vv3.c:3: error: passing 'void' to parameter of incompatible type 'int'
vv4.c:3: error: returning 'void' from a function with incompatible result type 'int'
vv5.c:3: error: invalid operands to binary expression ('void' and 'int')
vv6.c:3: error: invalid operands to binary expression ('void' and 'int')
vv7.c:3: error: invalid operands to binary expression ('int' and 'void')
vv8.c:3: error: invalid argument type 'void' to unary expression
vv9.c:3: error: invalid argument type 'void' to unary expression
vv10.c:3: error: statement requires expression of scalar type ('void' invalid)
vv11.c:3: error: used type 'void' where arithmetic or pointer type is required
vv12.c:3: error: invalid operands to binary expression ('void' and 'int')
vv13.c:3: error: operand of type 'void' where arithmetic or pointer type is required
vv14.c:3: error: argument type 'void' is incomplete
vv15.c:3: error: initializing 'int' with an expression of incompatible type 'void'
vv16.c:3: error: variable has incomplete type 'void'
vv17.c:3: error: cannot increment value of type 'void'
vv18.c:3: error: indirection requires pointer operand ('void' invalid)
vv19.c:3: error: cannot take the address of an rvalue of type 'void'
vv20.c:3: error: array subscript is not an integer
vv21.c:3: error: statement requires expression of integer type ('void' invalid)
vv22.c:3: error: initializing 'int' with an expression of incompatible type 'void'
vv23.c:3: error: initializing 'int *' with an expression of incompatible type 'void'
vv24.c:3: error: initializing 'struct S' with an expression of incompatible type 'void'
vv25.c:3: error: statement requires expression of integer type ('double' invalid)
vv26.c:3: error: statement requires expression of integer type ('int *' invalid)
vv27.c:3: error: statement requires expression of integer type ('struct S' invalid)
vv28.c:3: error: array subscript is not an integer
vv29.c:3: error: subscripted value is not an array, pointer, or vector
vv30.c:3: error: indirection requires pointer operand ('int' invalid)
vv31.c:3: error: expression is not assignable
vv32.c:3: error: expression is not assignable
vv33.c:3: error: cannot take the address of an rvalue of type 'int'
vv34.c:3: error: invalid operands to binary expression ('_Atomic(int)' and 'void')
vv35.c:3: error: invalid operands to binary expression ('struct S' and 'struct S')"
# ... AND C'S CASTS AND CALLS BESIDE IT (1.6.14; C17 6.5.4/2, 6.5.2.2/6): thirty-six bodies -- a cast's type is void or a
# scalar and its operand a scalar, in clang's order and words, GNU's union cast of a member's type; a pointer and a floating
# value convert to neither; a void value to a function with no prototype; the conditions of for, while and do. Through 1.6.13
# `(_Bool)s' and `(int)u' built, a void operand went to LLVM's parser, and the rest were `no conversion from'
cc_pre='struct S { int m; }; union U { int i; }; void f(void) {} enum E { E0 }; typedef int *IP; typedef int I; int k(); int k2() { return 0; } int (*kp)();\nint main(void) { int z = 1; struct S s = { 1 }; union U u = { 1 }; int *p = &z; double d = 1.5; char c = 0; (void)z; (void)s; (void)u; (void)p; (void)d; (void)c;'
check "C's casts and calls beside a void value are refused in clang's words at the line (1.6.14): a cast's type and operand by clang's order, GNU's union casts, a call with no prototype" "$(n=0; for body in 'int *q = (int *)f(); (void)q;' 'struct S t = (struct S)f(); (void)t;' '_Bool b = (_Bool)f(); (void)b;' 'double e = (double)f(); (void)e;' 'enum E e = (enum E)f(); (void)e;' 'int *q = (IP)f(); (void)q;' 'I i = (I)f(); (void)i;' 'for (; f(); ) break;' 'while (f()) break;' 'do { } while (f());' 'z = (f(), f()) + 1;' 'z = -(void)z;' 'z = (void)z ? 1 : 2;' 'z = f() || 1;' 'z = !(void)z;' 'z = ~f();' 'z = +f();' 'long l = (long)f(); (void)l;' 'z = (z ? f() : f()) + 1;' 'k(f());' 'z = k2(f());' 'z = kp(f());' 'k(1, f());' 'z = (int)s;' 'struct S t = (struct S)1; (void)t;' 'p = (int *)s;' 'd = (double)s;' 'z = (int)u;' 'enum E e = (enum E)s; (void)e;' '_Bool b = (_Bool)s; (void)b;' 'z = (int)(struct S){ 1 };' 'p = (int *)d;' 'd = (double)p;' 'union U v = (union U)c; (void)v;' 'union U v = (union U)f(); (void)v;' 'struct S t = (struct S)u; (void)t;'; do n=$((n + 1)); printf '%b\n    %s\n    return 0; }\n' "$cc_pre" "$body" > cc$n.c; "$CICILI" -std=c17 -fsyntax-only cc$n.c 2>&1 | head -1; done)" "cc1.c:3: error: operand of type 'void' where arithmetic or pointer type is required
cc2.c:3: error: used type 'struct S' where arithmetic or pointer type is required
cc3.c:3: error: operand of type 'void' where arithmetic or pointer type is required
cc4.c:3: error: operand of type 'void' where arithmetic or pointer type is required
cc5.c:3: error: operand of type 'void' where arithmetic or pointer type is required
cc6.c:3: error: operand of type 'void' where arithmetic or pointer type is required
cc7.c:3: error: operand of type 'void' where arithmetic or pointer type is required
cc8.c:3: error: statement requires expression of scalar type ('void' invalid)
cc9.c:3: error: statement requires expression of scalar type ('void' invalid)
cc10.c:3: error: statement requires expression of scalar type ('void' invalid)
cc11.c:3: error: invalid operands to binary expression ('void' and 'int')
cc12.c:3: error: invalid argument type 'void' to unary expression
cc13.c:3: error: used type 'void' where arithmetic or pointer type is required
cc14.c:3: error: invalid operands to binary expression ('void' and 'int')
cc15.c:3: error: invalid argument type 'void' to unary expression
cc16.c:3: error: invalid argument type 'void' to unary expression
cc17.c:3: error: invalid argument type 'void' to unary expression
cc18.c:3: error: operand of type 'void' where arithmetic or pointer type is required
cc19.c:3: error: invalid operands to binary expression ('void' and 'int')
cc20.c:3: error: argument type 'void' is incomplete
cc21.c:3: error: argument type 'void' is incomplete
cc22.c:3: error: argument type 'void' is incomplete
cc23.c:3: error: argument type 'void' is incomplete
cc24.c:3: error: operand of type 'struct S' where arithmetic or pointer type is required
cc25.c:3: error: used type 'struct S' where arithmetic or pointer type is required
cc26.c:3: error: operand of type 'struct S' where arithmetic or pointer type is required
cc27.c:3: error: operand of type 'struct S' where arithmetic or pointer type is required
cc28.c:3: error: operand of type 'union U' where arithmetic or pointer type is required
cc29.c:3: error: operand of type 'struct S' where arithmetic or pointer type is required
cc30.c:3: error: operand of type 'struct S' where arithmetic or pointer type is required
cc31.c:3: error: operand of type 'struct S' where arithmetic or pointer type is required
cc32.c:3: error: operand of type 'double' cannot be cast to a pointer type
cc33.c:3: error: pointer cannot be cast to type 'double'
cc34.c:3: error: cast to union type from type 'char' not present in union
cc35.c:3: error: cast to union type from type 'void' not present in union
cc36.c:3: error: used type 'struct S' where arithmetic or pointer type is required"
# ... AND AN OPERAND READ AS A VALUE IS NAMED BY ITS UNQUALIFIED TYPE (1.6.14; C17 6.3.2.1/2): twenty-two bodies -- a
# condition's, `?:''s, a unary operator's, `*''s, a cast's and a switch's operand of a `const', `volatile' or `_Atomic' type,
# named as clang names it, and a binary operator's, which keeps its qualifiers; Apple's block pointer under `*' and `[]',
# spelled `void (^)(void)', no pointer to either. Through 1.6.13 a unary operator's and a condition's words kept `const'
check "an operand read as a value is named by its unqualified type, a block pointer is no pointer (1.6.14)" "$(n=0; for body in 'const struct S cs = { 1 }; if (cs) z = 2;' 'const struct S cs = { 1 }; z = cs ? 1 : 2;' 'const struct S cs = { 1 }; z = cs && 1;' 'const struct S cs = { 1 }; z = -cs;' 'const struct S cs = { 1 }; z = ~cs;' 'const double cd = 1; switch (cd) { default: break; }' 'const struct S cs = { 1 }; while (cs) break;' 'const int cx = 1; z = *cx;' 'const struct S cs = { 1 }; z = !cs;' 'const struct S cs = { 1 }; z = (int)cs;' 'const double cd = 1; int *q = (int *)cd; (void)q;' 'const struct S cs = { 1 }; z = cs + 1;' 'const struct S cs = { 1 }; z = +cs;' 'const struct S cs = { 1 }; z = cs == cs;' 'const int *const cp = 0; z = cp * 2;' '_Atomic(int) ax = 1; z = *ax;' '_Atomic(double) ad = 1; switch (ad) { default: break; }' 'volatile struct S vs = { 1 }; z = -vs;' 'void (^b)(void) = 0; *b;' 'void (^b)(void) = 0; z = b[0] != 0;' 'int (^b)(int) = 0; z = 1[b];' 'void (^const b)(void) = 0; *b;'; do n=$((n + 1)); printf '%b\n    %s\n    return 0; }\n' "$cc_pre" "$body" > cq$n.c; "$CICILI" -std=c17 -fsyntax-only cq$n.c 2>&1 | head -1; done)" "cq1.c:3: error: statement requires expression of scalar type ('struct S' invalid)
cq2.c:3: error: used type 'struct S' where arithmetic or pointer type is required
cq3.c:3: error: invalid operands to binary expression ('const struct S' and 'int')
cq4.c:3: error: invalid argument type 'struct S' to unary expression
cq5.c:3: error: invalid argument type 'struct S' to unary expression
cq6.c:3: error: statement requires expression of integer type ('double' invalid)
cq7.c:3: error: statement requires expression of scalar type ('struct S' invalid)
cq8.c:3: error: indirection requires pointer operand ('int' invalid)
cq9.c:3: error: invalid argument type 'struct S' to unary expression
cq10.c:3: error: operand of type 'struct S' where arithmetic or pointer type is required
cq11.c:3: error: operand of type 'double' cannot be cast to a pointer type
cq12.c:3: error: invalid operands to binary expression ('const struct S' and 'int')
cq13.c:3: error: invalid argument type 'struct S' to unary expression
cq14.c:3: error: invalid operands to binary expression ('const struct S' and 'const struct S')
cq15.c:3: error: invalid operands to binary expression ('const int *const' and 'int')
cq16.c:3: error: indirection requires pointer operand ('int' invalid)
cq17.c:3: error: statement requires expression of integer type ('double' invalid)
cq18.c:3: error: invalid argument type 'struct S' to unary expression
cq19.c:3: error: indirection requires pointer operand ('void (^)(void)' invalid)
cq20.c:3: error: subscripted value is not an array, pointer, or vector
cq21.c:3: error: subscripted value is not an array, pointer, or vector
cq22.c:3: error: indirection requires pointer operand ('void (^)(void)' invalid)"
check "a function and an extern object that a block declares are in scope there, another unit defining them (1.6.14)" "$("$CICILI" "$R/link/blockfn_main.c" "$R/link/blockfn_def.c" -o blockfn 2>&1 && ./blockfn)" "42 7"
check "a struct or a union where C takes a scalar is refused in clang's words at its line (1.6.1, the forms beside): after !, beside && and ||, as the condition of ?:, if, while, do and for, under ++ and --, and under a unary -" "$(n=0; for body in 'int x = !sp;' 'int x = sp ? 1 : 0;' 'sp++;' 'int x = sp && 1;' 'int x = 1 || sp;' 'if (sp) return 1;' 'while (sp) { }' 'do { } while (sp);' 'for (; sp; ) { }' '--sp;' 'union U { int i; } u = { 1 }; if (u) return 1;' 'int x = -sp;'; do n=$((n + 1)); printf '%b\n    %s\n    return 0; }\n' "$ops_pre" "$body" > opr$n.c; "$CICILI" -std=c17 -fsyntax-only opr$n.c 2>&1 | head -1; done)" "opr1.c:3: error: invalid argument type 'struct P' to unary expression
opr2.c:3: error: used type 'struct P' where arithmetic or pointer type is required
opr3.c:3: error: cannot increment value of type 'struct P'
opr4.c:3: error: invalid operands to binary expression ('struct P' and 'int')
opr5.c:3: error: invalid operands to binary expression ('int' and 'struct P')
opr6.c:3: error: statement requires expression of scalar type ('struct P' invalid)
opr7.c:3: error: statement requires expression of scalar type ('struct P' invalid)
opr8.c:3: error: statement requires expression of scalar type ('struct P' invalid)
opr9.c:3: error: statement requires expression of scalar type ('struct P' invalid)
opr10.c:3: error: cannot decrement value of type 'struct P'
opr11.c:3: error: statement requires expression of scalar type ('union U' invalid)
opr12.c:3: error: invalid argument type 'struct P' to unary expression"
# ... and C's alone: C++'s pairs are not asked (ir_binary_operands/7), since a type that the desugaring gives is not
# always the program's -- test/cpp/run/autoptrdiff.cpp holds libc++ 22's form, and unaryplus.cpp C++'s `+'
# A NAME THAT THE PROGRAM DECLARES IS NO MACRO'S (1.6.2): a header of the program's own, included before <functional.pl>,
# whose function is named as one of its macros, names the program's function at the build that reads the header and at
# the build that the store serves the header's read to -- the store serves a header of the program's own only where no
# macro file came before it (ccl_inst_context/1), and the file gets a newer time between the two builds
check "a function of a header of the program's own, included before <functional.pl> and named as one of its macros, is the program's, at the build that reads the header and at the build that the store serves its read to (1.6.2)" "$(printf 'static int greater(int a, int b) { return a - b; }\n' > pn_hdr.h; printf '#include <stdio.h>\n#include "pn_hdr.h"\n#include <functional.pl>\nint main(void) { printf("%%d %%d\\n", greater(7, 3), less(1, 2)); return 0; }\n' > pn_main.c; "$CICILI" pn_main.c -o pn1 && ./pn1; touch -d "@$(( $(date +%s) + 5 ))" pn_main.c; "$CICILI" pn_main.c -o pn2 && ./pn2)" "4 1
4 1"
# THE GLOBAL MACROS YIELD AS WELL (1.6.9, the owner's rule: "Yes user implemented should win over ccllib's macros"):
# a program's own println, of its file or of a header of its own, is the program's, at the build that reads the
# header and at the build that the store serves its read to; clang's build of the same file prints the same line
check "... and a program's own function named as a global macro (println), of its file or of a header of its own, is the program's, at both builds, the owner's rule (1.6.9)" "$(printf '#include <stdio.h>\nstatic void println(const char *s) { printf("mine %%s\\n", s); }\nint main(void) { println("x"); return 0; }\n' > pn_std.c; "$CICILI" pn_std.c -o pn3 2>&1 && ./pn3; printf '#include <stdio.h>\nstatic void println(const char *s) { printf("own %%s\\n", s); }\n' > pn_std.h; printf '#include "pn_std.h"\nint main(void) { println("y"); return 0; }\n' > pn_std2.c; "$CICILI" pn_std2.c -o pn4 2>&1 && ./pn4; touch -d "@$(( $(date +%s) + 5 ))" pn_std2.c; "$CICILI" pn_std2.c -o pn5 2>&1 && ./pn5)" "mine x
own y
own y"
# A GLOBAL MACRO'S CALL BEFORE THE PROGRAM'S OWN DECLARATION OF ITS NAME (1.6.9): the macro took the call, and the
# program's println below it was not called, with no word -- `early' and `own late', where clang refuses the call; it is
# refused in clang's words at its line, at C17 and at C23, as 1.1.2 refuses a call of a function defined further down,
# and so is a macro file's macro that takes an argument unread (0.264's road, ccl_unread_call//3) where the program's
# own text declares its name further on. A
# name that a header of the system declares further on is no program's: the global clone before glibc's <sched.h> is
# the macro's still, as everywhere a header of the system names it
check "... and a call of a global macro by a name that the program's own text declares further on is refused in clang's words at its line, at C17 and at C23, a macro file's macro that takes an argument unread too; one by a name that a header of the system declares further on is the macro's (1.6.9)" "$(printf '#include <stdio.h>\nstatic void show(void) { println("early"); }\nstatic void println(const char *s) { printf("own %%s\\n", s); }\nint main(void) { show(); println("late"); return 0; }\n' > pn_late.c; "$CICILI" -std=c17 -fsyntax-only pn_late.c 2>&1 | head -1; "$CICILI" -std=c23 -fsyntax-only pn_late.c 2>&1 | head -1; printf '#include <stdio.h>\n#include <unread.pl>\nint main(void) { int s = 0; loop(i, 4, s += i); printf("%%d\\n", s); return 0; }\nstatic void loop(void) { }\n' > pn_unread.c; "$CICILI" -I "$R/run" -std=c17 -fsyntax-only pn_unread.c 2>&1 | head -1; printf '#define _GNU_SOURCE\n#include <stdio.h>\n#include <stdlib.h>\nstruct pt { int x; };\nstatic void use(void) { struct pt a = { 4 }; own struct pt *b = clone(&a); printf("%%d\\n", b->x); free(b); }\n#include <sched.h>\nint main(void) { use(); return 0; }\n' > pn_sched.c; "$CICILI" pn_sched.c -o pn6 2>&1 && ./pn6)" "pn_late.c:2: error: call to undeclared function 'println'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
pn_late.c:2: error: use of undeclared identifier 'println'
pn_unread.c:3: error: call to undeclared function 'loop'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
4"
# THE TRAPS' REFUSALS (1.6.10): a trap's call of another count, an argument of the verbose trap that is no constant string
# or holds a `$', and a trap or __builtin_unreachable taken as a value are refused in clang's words at their line, in C and in
# C++ -- each was `undeclared'; a constant object's name, which clang's evaluator reads, is its initializer's since 1.6.39 (its
# checks below). C++'s are built with -c
check "the traps' refusals in clang's words at their line (1.6.10): __builtin_trap and __builtin_debugtrap of an argument, __builtin_verbose_trap of one and of three, of an integer, of a plain array and of a \$, a trap and __builtin_unreachable taken as a value; in C++ an argument and a value -- a constant array and a constexpr pointer by name, refused by name until 1.6.39, build, as clang's do (the checks of 1.6.39 below)" "$(n=0; for body in 'int main(void) { __builtin_trap(1); return 0; }' 'int main(void) { __builtin_debugtrap(2); return 0; }' 'int main(void) { __builtin_verbose_trap("m"); return 0; }' 'int main(void) { __builtin_verbose_trap("c", "m", "x"); return 0; }' 'int main(void) { __builtin_verbose_trap("c", 0); return 0; }' 'static char m[] = "x";\nint main(void) { __builtin_verbose_trap("c", m); return 0; }' 'int main(void) { __builtin_verbose_trap("c", "costs $5"); return 0; }' 'int main(void) { void (*f)(void) = __builtin_trap; (void)f; return 0; }' 'int main(void) { void (*f)(void) = &__builtin_debugtrap; (void)f; return 0; }' 'int main(void) { void (*f)(void) = __builtin_unreachable; (void)f; return 0; }' 'static const char m[] = "x";\nint main(void) { __builtin_verbose_trap("c", m); return 0; }'; do n=$((n + 1)); printf '%b\n' "$body" > trapr$n.c; "$CICILI" -std=c17 -fsyntax-only trapr$n.c 2>&1 | head -1; done; n=0; for body in 'int main() { __builtin_trap(1); }' 'int main() { void (*f)() = __builtin_trap; (void)f; }' 'constexpr const char *m = "x";\nint main() { __builtin_verbose_trap("c", m); }'; do n=$((n + 1)); printf '%b\n' "$body" > trapp$n.cpp; "$ROOT/bin/cicilang++" -std=c++20 -c trapp$n.cpp -o trapp$n.o 2>&1 | head -1; done)" "trapr1.c:1: error: too many arguments to function call, expected 0, have 1
trapr2.c:1: error: too many arguments to function call, expected 0, have 1
trapr3.c:1: error: too few arguments to function call, expected 2, have 1
trapr4.c:1: error: too many arguments to function call, expected 2, have 3
trapr5.c:1: error: argument to __builtin_verbose_trap must be a pointer to a constant string
trapr6.c:2: error: argument to __builtin_verbose_trap must be a pointer to a constant string
trapr7.c:1: error: argument to __builtin_verbose_trap must not contain \$
trapr8.c:1: error: builtin functions must be directly called
trapr9.c:1: error: builtin functions must be directly called
trapr10.c:1: error: builtin functions must be directly called
trapp1.cpp:1: error: too many arguments to function call, expected 0, have 1
trapp2.cpp:1: error: builtin functions must be directly called"
# THE STREAMS AS C++'S (1.6.3): `cin >> a >> b' chains, a character is read after the white space before it, as C++'s
# skipws, and `while (cin >> x)' ends where the input does, the stream failed after it -- the ccllib gate's programs
# read no input, so this check gives cin its own; clang++'s build of the same program over std::cin prints the line
check "cin >> a >> b chains, cin >> c >> d reads characters after the white space, and while (cin >> x) ends at the end of the input, the stream failed (1.6.3)" "$(printf '#include <stdio.h>\n#include <iostream.pl>\nint main(void) {\n  int a = 0, b = 0, x = 0, n = 0, sum = 0;\n  char c = 0, d = 0;\n  cin >> a >> b;\n  cin >> c >> d;\n  while (cin >> x) { sum += x; n++; }\n  printf("%%d [%%c][%%c] %%d %%d %%d\\n", a + b, c, d, sum, n, fail(cin));\n  return 0;\n}\n' > sio.c; "$CICILI" sio.c -o sio && printf '3 4\n p\tq\n1 2 3\n' | ./sio)" "7 [p][q] 6 3 1"
# THE AMBITIOUS PROGRAM'S FINDINGS (0.290): a macro file's header under a relative -I with the program in another directory; an
# output file whose directory is not there; a header that was not read to its end, and a file that an #include of the program
# does not find, named under the build's error
check "a macro file's NAME.pl.h is found under a relative -I when the program is in another directory (0.290)" "$(mkdir -p rinc rsrc && echo 'rel_unused(x).' > rinc/rel.pl && echo 'int abs(int);' > rinc/rel.pl.h && printf '#include <rel.pl>\nint main(void) { return abs(-7) - 7; }\n' > rsrc/main.c && "$CICILI" -I rinc rsrc/main.c -o relinc 2>&1 && ./relinc; echo "exit $?")" "exit 0"
check "an output file whose directory is not there is refused by its path, before the build, and the errors are counted (0.290)" "$("$CICILI" -c "$R/run/forty2.c" -o no/such/dir/forty2.o 2>&1; echo "exit $?")" "no/such/dir/forty2.o: error: unable to open the output file: no such directory 'no/such/dir'
cicilang: 1 error(s)
exit 1"
check "a header of the program's own whose read stopped stops the build at its line, in the file's own words (0.290, 1.6.36) -- it was named in a note under the build's error, at its #include, as a library header's still is; clang says ./stop.h:2:9: error: expected expression" "$(printf 'int y_of_h;\nint x = ;\nint z_of_h;\n' > stop.h; printf '#include %s\nint main(void) { return z_of_h; }\n' '"stop.h"' > usestop.c; "$CICILI" -fsyntax-only usestop.c 2>&1 | grep -v '^In file included from' | head -2)" "./stop.h:2: error: syntax error: could not read this item (gave up near line 2)
cicilang: 1 error(s)"
# AN #include OF THE PROGRAM THAT FINDS NO FILE STOPS THE BUILD AT ITS LINE, AND ONE THAT NAMES NO FILE IS REFUSED (1.6.22;
# dr_missing_include/2, pp_do_include/6), in clang's words; the first was passed over, named in a note under a later error
# (0.290), and the second dropped with no word
check "an #include of the program that finds no file stops the build at its line, in clang's words, one in a group that is skipped is not looked for, and one that names no file is refused (1.6.22)" "$(printf '#include %s\n#if 0\n#include %s\n#endif\n#include %s\nint main(void) { return nope_value(); }\n' '"nope.h"' '"skipped.h"' '<nope/sys.h>' > usenope.c; "$CICILI" -fsyntax-only usenope.c 2>&1; echo "exit $?"; printf '#if 0\n#include %s\n#endif\nint main(void) { return 0; }\n' '"skipped.h"' > passnope.c; "$CICILI" -fsyntax-only passnope.c 2>&1; echo "exit $?"; printf '#include \\"x.h\\"\nint main(void) { return 0; }\n' > badinc.c; "$CICILI" -fsyntax-only badinc.c 2>&1; echo "exit $?")" "usenope.c:1: fatal error: 'nope.h' file not found
cicilang: 1 error(s)
exit 1
exit 0
badinc.c:1: error: expected \"FILENAME\" or <FILENAME>
cicilang: 1 error(s)
exit 1"
# ... AND -E STOPS AT ITS FILE'S OWN #include THAT FINDS NO FILE OR NAMES NONE (1.6.24; pp_e_top_file/1, dr_pp_thrown/2), as
# clang -E does; a header's is passed over still
check "-E stops at its file's own #include that finds no file or names none, in clang's words (1.6.24)" "$("$CICILI" -E usenope.c 2>&1 > /dev/null; echo "exit $?"; "$CICILI" -E badinc.c 2>&1 > /dev/null; echo "exit $?"; "$CICILI" -E passnope.c > /dev/null 2>&1; echo "exit $?")" "usenope.c:1: fatal error: 'nope.h' file not found
exit 1
badinc.c:1: error: expected \"FILENAME\" or <FILENAME>
exit 1
exit 0"
case $(uname -s) in Linux)   # glibc's headers: <limits.h> holds <sys/cdefs.h>, whose raw read threw; <getopt.h> two headers that were read in part
check "no header of the C library is named under an error that is not its own (0.290)" "$(printf '#include <stdio.h>\n#include <limits.h>\n#include <getopt.h>\n#include <netdb.h>\nint main(void) { return nope_value(); }\n' > nonote.c; "$CICILI" -fsyntax-only nonote.c 2>&1; echo "exit $?")" "nonote.c:5: error: call to undeclared function 'nope_value'; ISO C99 and later do not support implicit function declarations [-Wimplicit-function-declaration]
cicilang: 1 error(s)
exit 1" ;;
esac
case $(uname -m) in arm64|aarch64) AJ=b ;; *) AJ=jmp ;; esac   # the machine's jump (0.247: an Apple silicon Mac has no `jmp')
check "GNU's asm goto is lowered, a callbr (0.231), and an asm output that carries a pointer is refused by name (0.215)" "$(printf 'int main(void) {\n  asm goto("'"$AJ"' %%l0" :::: out);\n  return 1;\nout:\n  return 0;\n}\n' > asmgoto.c; "$CICILI" -c asmgoto.c > asmgoto.out 2>&1; echo "asm goto: exit $?"; head -1 asmgoto.out; printf 'int main(void) {\n  int x = 0, *p = &x;\n  asm("" : "=r"(p));\n  return *p;\n}\n' > asmptr.c; "$CICILI" -fsyntax-only asmptr.c 2>&1 | head -1)" "asm goto: exit 0
asmptr.c:3: error: not lowered yet: asm_pointer_output (function main)"
check "an asm goto whose jump would run a cleanup -- a defer, a C++ destructor -- is refused by name, as clang refuses it (0.231)" "$(printf 'int f(int k) {\n  {\n    defer(k) { (void)k; }\n    asm goto("" :::: out);\n  }\n  return 1;\nout:\n  return 0;\n}\nint main(void) { return f(1); }\n' > asmdefer.c; "$CICILI" -c asmdefer.c 2>&1 | head -1; printf 'struct N { int v; ~N(); };\nN::~N() {}\nint f(int x) {\n  { N n{x}; asm goto("" :::: out); }\n  return 1;\nout:\n  return 0;\n}\nint main() { return f(1); }\n' > asmdtor.cpp; "$ROOT/bin/cicilang++" -c asmdtor.cpp 2>&1 | head -1)" "asmdefer.c:4: error: not lowered yet: asm_goto_over_defer(out) (function f)
asmdtor.cpp:4: error: not lowered yet: asm_goto_over_defer(out) (function f)"
check "a syntax error names the file and the line" "$(printf 'int f(void) { return ; ; }\nint h( { }\n' > bad.c; "$CICILI" -c bad.c 2>&1 | head -1)" "bad.c:2: error: syntax error: could not read this item (gave up near line 2)"
check "an identifier's characters past ASCII by the level (0.221): C17 takes the euro sign and a middle dot, C23 does not, C99 no combining mark" "$(printf 'int a\342\202\254b = 1;\n' > euro.c; printf 'int \302\267x = 1;\n' > mdot.c; printf 'int x\314\201 = 1;\n' > comb.c; "$CICILI" -std=c17 -fsyntax-only euro.c mdot.c 2>&1; echo "c17 $?"; "$CICILI" -std=c23 -fsyntax-only euro.c 2>&1 | head -1; "$CICILI" -std=c23 -fsyntax-only mdot.c 2>&1 | head -1; "$CICILI" -std=c99 -fsyntax-only comb.c 2>&1 | head -1)" "c17 0
euro.c:1: error: character <U+20AC> not allowed in an identifier
mdot.c:1: error: character <U+00B7> not allowed at the start of an identifier
comb.c:1: error: character <U+0301> not allowed in an identifier"
check "__STDC_VERSION__ by the level (0.221): C99's, C11's, C17's and C23's" "$(printf 'long v = __STDC_VERSION__;\n' > ver.c; for s in c99 c11 c17 c23; do "$CICILI" -std=$s -E ver.c | grep -o '[0-9][0-9]*[lL]'; done | tr '\n' ' ')" "199901L 201112L 201710L 202311L "   # a number as written since 0.228, as clang's -E writes it
check "no -std= is ignored (0.257): clang's old names take their levels; C2y, a value clang does not name and a level of the other language are refused, in clang's words" "$(for s in c1x gnu9x iso9899:201x iso9899:2024; do "$CICILI" -std=$s -E ver.c | grep -o '[0-9][0-9]*[lL]'; done | paste -s -d ' ' -; for s in c2y foo c++20; do "$CICILI" -std=$s -E ver.c 2>&1; done; printf 'int main() { return 0; }\n' > stdok.cpp; "$ROOT/bin/cicilang++" -std=c17 -fsyntax-only stdok.cpp 2>&1)" "201112L 199901L 201112L 202311L
cicilang: error: unsupported C standard '-std=c2y' (C99 to C23)
cicilang: error: invalid value 'foo' in '-std=foo'
cicilang: error: invalid argument '-std=c++20' not allowed with 'C'
cicilang++: error: invalid argument '-std=c17' not allowed with 'C++'"
# -E AS CLANG WRITES IT (0.228): a literal, a number, a digraph and an alternative token as written, a name written with a
# universal character name its character, and `#x' of such a name its spelling -- the text compared with clang's, white space
# aside (test/c/espell.c, test/cpp/espell.cpp)
check "-E writes literals, numbers, digraphs and #x as clang -E does (0.228)" "$("$CICILI" -E "$R/espell.c" | tr -d ' \t\n')" "$(clang -E -P "$R/espell.c" | tr -d ' \t\n')"
check "... and in C++ alternative tokens, raw strings and named characters (0.228)" "$("$ROOT/bin/cicilang++" -std=c++23 -E "$ROOT/test/cpp/espell.cpp" | tr -d ' \t\n')" "$(clang++ -std=c++23 -E -P "$ROOT/test/cpp/espell.cpp" | tr -d ' \t\n')"
# the store: hello.c and its headers are there by now; a build of it is seconds, not the forty of a first read
s1=$(date +%s); "$CICILI" "$R/run/hello.c" -o hello2 >/dev/null; t_second=$(( $(date +%s) - s1 ))
check "the store: a build of hello.c after the first is served from it, under 10 s ($t_second s)" "$( [ "$t_second" -lt 10 ] && echo served || echo "slow")" "served"
# the IR beside the units: a rebuild of two files after one changed redoes that one, the other's IR served
cp "$R/link/main.c" "$R/link/lib.c" "$R/link/lib.h" . && "$CICILI" main.c lib.c -o two >/dev/null 2>&1
second=$("$CICILI" -v main.c lib.c -o two 2>&1 | grep -c "served .* from the store")
touch -t 203001010000 lib.c
third=$("$CICILI" -v main.c lib.c -o two 2>&1 | grep -ao "served main.c\|check and lower lib.c" | tr '\n' ' ')
check "the store: a rebuild after one file changed redoes one file, the other's IR served" "$second-$third" "2-served main.c check and lower lib.c "
# THE C++ IR CACHE (0.221): a second build of an unchanged C++ file is served its IR from ~/.cicilang/cpp/ir; a change to it
# lowers it again
printf '#include <cstdio>\nint main() { std::printf("ir %%d\\n", 7); return 0; }\n' > ircache.cpp
rm -f "$HOME"/.cicilang/cpp/ir/ircache.cpp-*.ll
irfirst=$(CICILANG_NO_IR_CACHE= "$ROOT/bin/cicilang++" -v ircache.cpp -o irc1 2>&1 | grep -ac 'served ircache.cpp from the IR cache')
irsecond=$(CICILANG_NO_IR_CACHE= "$ROOT/bin/cicilang++" -v ircache.cpp -o irc2 2>&1 | grep -ac 'served ircache.cpp from the IR cache'; ./irc2)
printf '#include <cstdio>\nint main() { std::printf("ir %%d\\n", 8); return 0; }\n' > ircache.cpp
irthird=$(CICILANG_NO_IR_CACHE= "$ROOT/bin/cicilang++" -v ircache.cpp -o irc3 2>&1 | grep -ac 'served ircache.cpp from the IR cache'; ./irc3)
check "the C++ IR cache: a rebuild is served its IR, a changed file lowered again" "$irfirst $irsecond $irthird" "0 1
ir 7 0
ir 8"
# THE FILE THAT A MACRO FILE LOADS (0.282): a macro file may load another by a directive, as ccllib's <set.pl> loads
# tree.pl, and a change of the loaded file reaches the next build -- a unit kept in the store, its IR there and a C++
# file's kept IR name it with the macro file (ccl_macro_loads/2). Until 0.282 they named the macro file alone, and both
# builds were served what they had kept. A third build, with no change, is served
mkdir -p mlib/mload && echo 'mload_inner(int(1)).' > mlib/mload/inner.pl
printf ':- ensure_loaded(library(mload/inner)).\nmload_value(_, R) :- mload_inner(R).\n' > mouter.pl
printf '#include <stdio.h>\n#include "mouter.pl"\nint main(void) { printf("%%d\\n", mload_value(0)); return 0; }\n' > mload.c
cp mload.c mload.cpp; rm -f "$HOME"/.cicilang/cpp/ir/mload.cpp-*.ll
mlc() { COCOLOG_LIBRARY="$D/mlib:$COCOLOG_LIBRARY" "$CICILI" "$@"; }
mlp() { CICILANG_NO_IR_CACHE= COCOLOG_LIBRARY="$D/mlib:$COCOLOG_LIBRARY" "$ROOT/bin/cicilang++" "$@"; }
ml1=$(mlc mload.c -o ml1 2>&1 && ./ml1; mlp mload.cpp -o mp1 2>&1 && ./mp1)
echo 'mload_inner(int(2)).' > mlib/mload/inner.pl; touch -t 203001010000 mlib/mload/inner.pl
ml2=$(mlc mload.c -o ml2 2>&1 && ./ml2; mlp mload.cpp -o mp2 2>&1 && ./mp2)
ml3=$(mlc -v mload.c -o ml3 2>&1 | grep -ac 'served mload.c from the store'; mlp -v mload.cpp -o mp3 2>&1 | grep -ac 'served mload.cpp from the IR cache')
check "the file that a macro file loads: its change reaches the next build, in C and in C++ (0.282)" "$(echo $ml1 / $ml2 / $ml3)" "1 1 / 2 2 / 1 1"
# A FILE THAT AN #include INSIDE AN ITEM PUTS IN PLACE (0.310): its text is the unit's (pp_splice_include/4), and its change
# reaches the next build -- the unit kept in the store, its IR there and a C++ file's kept IR name it ('$spliced_files'/1) --,
# in the program's own header, whose enum's rows its own read puts in place, and in the file. A round changes one file: a
# round that changed both was seen through the file's alone. A last build, with no change, is served. And a function's
# body that an #include gives in the program's own header: in C its raw read stops there (the reader's clause of a block's
# tok(pp)), and the preprocessed read that names the body's file takes the header; a raw read that went past it named no
# such file, and the body's change was served the old build
printf '7\n' > splv.def; printf 'A,\nB,\n' > splh.def
printf '#ifndef SPLH_H\n#define SPLH_H\nenum {\n#include "splh.def"\nNH };\n#endif\n' > splh.h
printf '#include <stdio.h>\n#include "splh.h"\nstatic const int v[] = {\n#include "splv.def"\n};\nint main(void) { printf("%%d %%d\\n", v[0], (int)NH); return 0; }\n' > splice.c
cp splice.c splice.cpp; rm -f "$HOME"/.cicilang/cpp/ir/splice.cpp-*.ll "$HOME"/.cicilang/cpp/ir/splbody.cpp-*.ll
spp() { CICILANG_NO_IR_CACHE= "$ROOT/bin/cicilang++" "$@"; }
sp1=$("$CICILI" splice.c -o sp1 2>&1 && ./sp1; spp splice.cpp -o spq1 2>&1 && ./spq1)
printf 'A,\nB,\nC,\n' > splh.def; touch -t 203001010000 splh.def
sp2=$("$CICILI" splice.c -o sp2 2>&1 && ./sp2; spp splice.cpp -o spq2 2>&1 && ./spq2)
printf '8\n' > splv.def; touch -t 203001010000 splv.def
sp3=$("$CICILI" splice.c -o sp3 2>&1 && ./sp3; spp splice.cpp -o spq3 2>&1 && ./spq3)
sp4=$("$CICILI" -v splice.c -o sp4 2>&1 | grep -ac 'served splice.c from the store'; spp -v splice.cpp -o spq4 2>&1 | grep -ac 'served splice.cpp from the IR cache')
printf '#ifndef SPLB_H\n#define SPLB_H\nstatic int splb(void) {\n    int s = 0;\n#include "splb_body.inc"\n    return s;\n}\n#endif\n' > splb.h; printf 's += 1;\n' > splb_body.inc
printf '#include <stdio.h>\n#include "splb.h"\nint main(void) { printf("%%d\\n", splb()); return 0; }\n' > splbody.c; cp splbody.c splbody.cpp
sb1=$("$CICILI" splbody.c -o sb1 2>&1 && ./sb1; spp splbody.cpp -o sbq1 2>&1 && ./sbq1)
printf 's += 2;\n' > splb_body.inc; touch -t 203001010000 splb_body.inc
sb2=$("$CICILI" splbody.c -o sb2 2>&1 && ./sb2; spp splbody.cpp -o sbq2 2>&1 && ./sbq2)
check "a file that an #include inside an item puts in place, in its own header and in the file, a body's in its own header: its change reaches the next build, in C and in C++ (0.310)" "$(echo $sp1 / $sp2 / $sp3 / $sp4 / $sb1 / $sb2)" "7 2 7 2 / 7 3 7 3 / 8 3 8 3 / 1 1 / 1 1 / 2 2"
# AN #include PUT IN PLACE WHERE AN ITEM NEEDS IT (0.310; pp_top_inner/0): right after `=', between digraphs, in a
# parameter list and in a bound, and a file that a #pragma once has run put in place once; and in the program's own
# header, among a struct's members, among member declarators and among init declarators, where the raw read stops and the
# preprocessed read puts the text in place (the reader's clauses of a tok(pp)). Each as C and as C++, each number clang's
printf '{ 1, 2, 3 }\n' > ip_rows.inc; printf '4, 5, 6\n' > ip_flat.inc; printf 'int a, int b\n' > ip_params.inc; printf '5\n' > ip_n.inc
printf '#pragma once\n1, 2,\n' > ip_once.inc; printf 'int x;\nint y;\n' > ip_fields.inc; printf 'a, b\n' > ip_names.inc; printf 'a3 = 1,\n' > ip_first.inc
printf '#ifndef IP_M_H\n#define IP_M_H\nstruct im {\n#include "ip_fields.inc"\n};\n#endif\n' > ip_m.h
printf '#ifndef IP_D_H\n#define IP_D_H\nstruct id { int\n#include "ip_names.inc"\n; };\n#endif\n' > ip_d.h
printf '#ifndef IP_I_H\n#define IP_I_H\nstatic const int\n#include "ip_first.inc"\nb3 = 2;\n#endif\n' > ip_i.h
printf '#include <stdio.h>\n#include "ip_m.h"\n#include "ip_d.h"\n#include "ip_i.h"\nstatic const int t[] =\n#include "ip_rows.inc"\n;\nstatic const int dg[] = <%%\n#include "ip_flat.inc"\n%%>;\nstatic int add(\n#include "ip_params.inc"\n) { return a + b; }\nstatic int arr[\n#include "ip_n.inc"\n];\nstatic const int po[] = {\n#include "ip_once.inc"\n#include "ip_once.inc"\n};\nint main(void) { printf("%%d %%d %%d %%d %%d %%d %%d %%d %%d\\n", (int)(sizeof t / sizeof t[0]), t[2], dg[2], add(2, 3), (int)(sizeof arr / sizeof arr[0]), (int)(sizeof po / sizeof po[0]), (int)sizeof(struct im), (int)sizeof(struct id), a3 + b3); return 0; }\n' > inplace.c
cp inplace.c inplace.cpp
check "an #include put in place after =, between digraphs, in a parameter list and a bound, once under #pragma once, and among an own header's members, member declarators and init declarators, as C and as C++ (0.310)" "$("$CICILI" inplace.c -o ipc 2>&1 && ./ipc; "$ROOT/bin/cicilang++" inplace.cpp -o ipp 2>&1 && ./ipp)" "3 3 6 5 5 2 8 8 3
3 3 6 5 5 2 8 8 3"
# A DIAGNOSTIC OF A ROW THAT AN #include PUTS IN PLACE NAMES THE #include'S LINE (0.310; pp_reline_key/2): the row's
# tokens stand there, in the program's file, where they named their own file's line under the program's file's name
printf 'int main(void) {\n    int s = 0;\n#include "ipbad.inc"\n    return s;\n}\n' > ipbad.c; printf 's += undeclared_y;\n' > ipbad.inc; cp ipbad.c ipbad.cpp
check "a diagnostic of a row that an #include puts in place names the #include's line, in C and in C++ (0.310)" "$("$CICILI" -c ipbad.c -o ipbad.o 2>&1 | head -1 | cut -d: -f1-2; "$ROOT/bin/cicilang++" -c ipbad.cpp -o ipbadp.o 2>&1 | head -1 | cut -d: -f1-2)" "ipbad.c:3
ipbad.cpp:3"
# ONE BUILD AT A TIME OVER THE STORE (0.240): four builds at once over one fresh store take KB.lock in turn -- without it
# three died of a bus error and the store was left so damaged that every later build failed -- and one more build over
# that store after them runs; no lock is left
pk="$D/kbpar"
for n in hello forty2 owners btree; do ( CICILANG_KB="$pk" "$CICILI" "$R/run/$n.c" -o "par_$n" > "par_$n.log" 2>&1 < /dev/null ) & done; wait
par=$(for n in hello forty2 owners btree; do if [ -x "par_$n" ]; then echo "$n built"; else echo "$n failed"; fi; done | tr '\n' ' ')
after=$(CICILANG_KB="$pk" "$CICILI" "$R/run/hello.c" -o parlast 2>&1 && ./parlast; ls -d "$pk.lock" 2>/dev/null)
check "builds at once over one store take its lock in turn, the store sound after" "$par/$after" "hello built forty2 built owners built btree built /hello, cicilang"
mkdir -p hdrnames/inc; printf 'static int leaky(void) {\n    char *p = (char *) 0;\n    p = (char *) __builtin_malloc(4);\n    return p != 0;\n}\n' > hdrnames/leak.h; printf 'static int setc(void) {\n    const int x = 1;\n    x = 2;\n    return x;\n}\n' > hdrnames/inc/cst.h
printf '#include "leak.h"\nint main(void) { return leaky(); }\n' > hdrnames/a.c; printf '#include "inc/cst.h"\nint main(void) { return setc(); }\n' > hdrnames/b.c
check "C: an error in a function of the program's own header names the header and its line, as clang does (1.6.36): the check's in ./leak.h and the lowering's in ./inc/cst.h -- each was the user's file with the header's line" "$(cd hdrnames && for f in a b; do "$CICILI" -c $f.c -o $f.o 2>&1 | grep -v '^In file included from' | head -1 | cut -d: -f1-3; done)" "./leak.h:4: error
./inc/cst.h:3: error"
printf 'static int bad2(void) { return 1 +; }\n' > hdrnames/syn.h; printf '#include "syn.h"\nstatic int f2(void) { return 2; }\n' > hdrnames/outer.h
printf '#include "syn.h"\nint main(void) { return bad2(); }\n' > hdrnames/c.c; printf '#include "outer.h"\nint main(void) { return f2(); }\n' > hdrnames/d.c
check "C: a header of the program's own that no read takes stops the build at its line (1.6.36), included by the file and by another such header -- each was an undeclared call at the user's line, where clang says ./syn.h:1:35: error: expected expression" "$(cd hdrnames && for f in c d; do "$CICILI" -c $f.c -o $f.o 2>&1 | grep -v '^In file included from' | head -1; done)" "./syn.h:1: error: syntax error: could not read this item (gave up near line 1)
./syn.h:1: error: syntax error: could not read this item (gave up near line 1)"
printf 'int x;\nstruct bag { foo items; int n; };\n' > hdrnames/unk.h; printf '#include "unk.h"\nint main(void) { struct bag b = { 0 }; (void) b; return x; }\n' > hdrnames/e.c
check "C: a type name that nothing declares in a header of the program's own is refused at the header's line, under its name (1.6.36), as clang refuses it" "$(cd hdrnames && "$CICILI" -c e.c -o e.o 2>&1 | grep -v '^In file included from' | head -1)" "./unk.h:2: error: unknown type name 'foo'"
check "C: an error in a header is led by the includes that brought it, the outermost first, as clang leads its own (1.6.37): a stopped header that a header of the file includes, clang's two lines, and the check's error in ./leak.h -- each error stood alone" "$(cd hdrnames && "$CICILI" -c d.c -o d.o 2>&1 | head -2; "$CICILI" -c a.c -o a.o 2>&1 | head -1)" "In file included from d.c:1:
In file included from ./outer.h:1:
In file included from a.c:1:"
check "C: a type name that nothing declares is refused at its declaration's line in clang's words (1.6.36): a global, a parameter, a pointer result, a typedef, a member of a struct on the struct's line and a local struct's pointer member -- the first two were not lowered yet: typedef(foo) at no line, the member no_member's words, and the other three were built" "$(n=0; for src in 'foo g;
int main(void) { return 0; }' 'static int f(foo a) { (void) a; return 0; }
int main(void) { return f(0); }' 'static foo *mk(void) { return 0; }
int main(void) { return mk() != 0; }' 'typedef foo bar;
int main(void) { return 0; }' 'struct bag { foo items; int n; };
int main(void) { struct bag b = { 0 }; (void) b; return 0; }' 'int main(void) {
    struct { foo *p; } s = { 0 };
    (void) s;
    return 0;
}'; do n=$((n + 1)); printf "$src\n" > unktype$n.c; "$CICILI" -std=c23 -c unktype$n.c -o unktype$n.o 2>&1 | head -1; done)" "unktype1.c:1: error: unknown type name 'foo'
unktype2.c:1: error: unknown type name 'foo'
unktype3.c:1: error: unknown type name 'foo'
unktype4.c:1: error: unknown type name 'foo'
unktype5.c:1: error: unknown type name 'foo'
unktype6.c:2: error: unknown type name 'foo'"
check "C: a type name that nothing declares in a block's declaration is clang's use of an undeclared identifier (1.6.37), a pointer's, an object's and a for's own -- a for's was not lowered yet: typedef(widget), the others unknown type name -- and a block's tag's member keeps unknown type name" "$(n=0; for src in 'int main(void) {
    widget *x = 0;
    (void) x;
    return 0;
}' 'int main(void) {
    widget y;
    (void) y;
    return 0;
}' 'int main(void) {
    for (widget i = 0; i < 2; i++) {}
    return 0;
}' 'int main(void) {
    struct { widget *p; } s = { 0 };
    (void) s;
    return 0;
}'; do n=$((n + 1)); printf "$src\n" > blkunk$n.c; "$CICILI" -std=c23 -c blkunk$n.c -o blkunk$n.o 2>&1 | head -1; done)" "blkunk1.c:2: error: use of undeclared identifier 'widget'
blkunk2.c:2: error: use of undeclared identifier 'widget'
blkunk3.c:2: error: use of undeclared identifier 'widget'
blkunk4.c:2: error: unknown type name 'widget'"
check "C: a compound literal of a block, read after the block, is a borrow of a dead object, its words naming it a compound literal (1.6.37) -- it was built" "$(printf 'int main(void) { int *p; { p = &(int){ 1 }; } return *p; }\n' > cldead.c; "$CICILI" -c cldead.c -o cldead.o 2>&1 | head -1)" "cldead.c:1: error: use of a borrow after its owner was consumed: 'p' in borrowed_from('a compound literal') (function main)"
# A VERBOSE TRAP'S STRING THROUGH A CONSTANT OBJECT'S NAME (1.6.39): a constant array of characters and a constant pointer to
# characters of the file are read as their initializers, as clang's evaluator reads them; they were `not lowered yet:
# verbose_trap_string(m)'
check "-g: a verbose trap's strings through a constant object's name, a constant array's and a constant pointer's, and one moved by a constant, as clang 23's (1.6.39)" "$(printf 'static const char m[] = "my message";\nconst char *const k = "other";\nint main(int argc, char **argv) {\n  if (argc > 5) __builtin_verbose_trap("cat", m);\n  if (argc > 6) __builtin_verbose_trap(k, m + 3);\n  return 0;\n}\n' > vtobj.c; "$CICILI" -g -S -emit-llvm vtobj.c -o vtobj.ll 2>&1 | head -1; grep -o '__clang_trap_msg[^"]*' vtobj.ll | sort -u)" '__clang_trap_msg$cat$my message
__clang_trap_msg$other$message'
# ... AND A FUNCTION'S, KEYED BY ITS ADDRESS (1.6.39, ir_trap_key/2): a local constant array that hides a global of its name and
# a static local are read as clang reads them; a global array that is not constant is refused in clang's words
check "-g: a verbose trap's string through a local constant array that hides a global and through a static local, as clang 23's, and a global array that is not constant refused in clang's words (1.6.39)" "$(printf 'static const char m[] = "g";\nint f(int argc) { const char m[] = "f local"; if (argc > 5) __builtin_verbose_trap("c", m); return 0; }\nint main(int argc, char **argv) {\n  char m[] = "plain";\n  static const char s[] = "static local";\n  if (argc > 5) __builtin_verbose_trap("c", s);\n  return f(argc) + (int)sizeof m - 6;\n}\n' > vtloc.c; "$CICILI" -g -S -emit-llvm vtloc.c -o vtloc.ll 2>&1 | head -1; grep -o '__clang_trap_msg[^"]*' vtloc.ll | sort -u; printf 'static char n[] = "x";\nint main(int argc, char **argv) {\n  if (argc > 5) __builtin_verbose_trap("c", n);\n  return 0;\n}\n' > vtplain.c; "$CICILI" -c vtplain.c -o vtplain.o 2>&1 | head -1)" '__clang_trap_msg$c$f local
__clang_trap_msg$c$static local
vtplain.c:3: error: argument to __builtin_verbose_trap must be a pointer to a constant string'
# A DEAD BRANCH'S LIMITS (1.6.39, ir_dead_branch/3): clang's code generation emits a branch that holds a label, and one whose
# condition does not fold, so a call of a function that GCC's error marks in either is refused in its words
check "C: GCC's error attribute in a branch that clang's code generation emits -- one with a label, one whose condition does not fold --, in clang's words (1.6.39)" "$(n=0; for src in '__attribute__((error("never call"))) void f(void);
int main(int argc, char **argv) { if (0) { lbl: f(); } if (argc > 9) goto lbl; return 0; }' '__attribute__((error("never call"))) void f(void);
int main(int argc, char **argv) {
  if (argc > 3) f();
  return 0;
}'; do n=$((n + 1)); printf "$src\n" > deadbr$n.c; "$CICILI" -c deadbr$n.c -o deadbr$n.o 2>&1 | head -1; done)" "deadbr1.c:2: error: call to 'f' declared with 'error' attribute: never call
deadbr2.c:3: error: call to 'f' declared with 'error' attribute: never call"
# AN `extern inline' WITHOUT GCC'S gnu_inline IS C99'S EXTERNAL DEFINITION (1.6.39, ccl_gnu_inline_item/3): defined again, it is
# refused in clang's words (1.6.41, ccl_redef_words/5) -- a GNU mode's own where the `extern inline' definition is the first, the
# plain words under -std=c17 and where it is the second
check "C: an extern inline function without gnu_inline, defined again, is refused in clang's words: a GNU mode's where it is the first definition, the plain ones under -std=c17 and where it is the second (1.6.39, 1.6.41)" "$(printf '#include <stdio.h>\nextern inline int k(int x) { return x + 1; }\nint k(int x) { return x + 2; }\nint main(void) { printf("%%d\\n", k(1)); return 0; }\n' > einl.c; printf 'int k(int x) { return x + 2; }\nextern inline int k(int x) { return x + 1; }\nint main(void) { return k(1); }\n' > einl2.c; "$CICILI" -c einl.c -o einl.o 2>&1 | head -1; "$CICILI" -std=c17 -c einl.c -o einl.o 2>&1 | head -1; "$CICILI" -c einl2.c -o einl2.o 2>&1 | head -1)" "einl.c:3: error: redefinition of a 'extern inline' function 'k' is not supported in C99 mode
einl.c:3: error: redefinition of 'k'
einl2.c:2: error: redefinition of 'k'"
# ... AND A READ'S NOTES END WITH ITS WALK (1.6.41): of two files in one build, the second's plain definitions defined again are
# the plain words, though the first defined an `extern inline' function of the name
check "C: a read's notes of extern inline definitions end with its walk: a second file's plain redefinition keeps the plain words (1.6.41)" "$(printf 'extern inline int k(int x) { return x + 1; }\nint use_k(void) { return k(1); }\n' > eia.c; printf 'int k(int x) { return x; }\nint k(int x) { return x + 2; }\n' > eib.c; "$CICILI" -c eia.c eib.c 2>&1 | grep error | head -1)" "eib.c:2: error: redefinition of 'k'"
# GCC'S weak ACROSS TWO UNITS (1.6.40): a strong definition of the other unit is the one that the link takes, a function's and
# an object's, and a weak declaration that the other unit defines is no null address, as clang's link has them
# ... AND A DECLARATOR'S OWN ATTRIBUTE IS ITS OWN (1.6.40, ccl_gattr_take/2): the specifiers' reach each declarator, one after
# a declarator reaches that one alone
check "C: GCC's weak and section of the specifiers reach each declarator, a declarator's own that one alone, in the IR (1.6.40)" "$(printf 'int v __attribute__((weak)) = 1, u = 3;\n__attribute__((section("sx"))) int a = 1, b = 2;\nint main(void) { return v + u + a + b - 7; }\n' > wdecl.c; "$CICILI" -S -emit-llvm wdecl.c -o wdecl.ll 2>&1 | head -1; grep '^@[uvab] =' wdecl.ll | sort)" '@a = global i32 1, section "sx"
@b = global i32 2, section "sx"
@u = global i32 3
@v = weak global i32 1'
check "C: GCC's weak across two units -- the other unit's strong definitions of a function and an object win, and a weak declaration it defines is called -- as clang's (1.6.40)" "$(printf '#include <stdio.h>\n__attribute__((weak)) int f(void) { return 1; }\n__attribute__((weak)) int v = 1;\n__attribute__((weak)) int g(void);\nint main(void) { printf("%%d %%d %%d\\n", f(), v, g ? g() : 0); return 0; }\n' > weaka.c; printf 'int f(void) { return 2; }\nint v = 5;\nint g(void) { return 9; }\n' > weakb.c; "$CICILI" weaka.c weakb.c -o weakab 2>&1 | head -2; ./weakab)" "2 5 9"
# A VOID VARIABLE OF A typeof OR decltype TYPE NAMES THE TYPE AS WRITTEN (1.6.41; ccl_typeof_here/2's spelled operand,
# ir_typeof_words/2, cpp_decl_pieces/6): `typeof' and `__typeof__' alike in C, `decltype' in C++, a call over calls among them,
# and a pointer to such a type builds, as clang's and clang++'s do
check "C and C++: a void variable of a typeof or decltype type names the type as written, in clang's words -- typeof and __typeof__, a call over calls, decltype in C++ -- and a pointer to one builds (1.6.41)" "$(printf 'void f(void);\nint main(void) {\n  typeof(f()) x;\n  return 0;\n}\n' > tyv1.c; printf 'int g(int);\nvoid h(int, int);\nint main(void) {\n  __typeof__(h(1, g(2))) w;\n  return 0;\n}\n' > tyv2.c; printf 'void f(void);\nint main(void) {\n  typeof(f()) *p = 0;\n  __typeof__(f()) *q = p;\n  return p == q ? 0 : 1;\n}\n' > tyv3.c; printf 'void f();\nint main() {\n  decltype(f()) z;\n  return 0;\n}\n' > tyv4.cpp; "$CICILI" -std=c23 -c tyv1.c -o tyv1.o 2>&1 | head -1; "$CICILI" -c tyv2.c -o tyv2.o 2>&1 | head -1; "$CICILI" -std=c23 tyv3.c -o tyv3 2>&1 | head -1; ./tyv3; echo "exit $?"; "$ROOT/bin/cicilang++" -c tyv4.cpp -o tyv4.o 2>&1 | head -1)" "tyv1.c:3: error: variable has incomplete type 'typeof (f())' (aka 'void')
tyv2.c:4: error: variable has incomplete type 'typeof (h(1, g(2)))' (aka 'void')
exit 0
tyv4.cpp:3: error: variable has incomplete type 'decltype(f())' (aka 'void')"
# THE VERBOSE TRAP'S ARGUMENTS AS ITS `const char *' PARAMETERS (1.6.42; ir_trap_param/1): a value that no `const char *'
# takes is refused in clang 23's words of a call's argument, before the trap's own words -- in C a wide, UTF-16 and UTF-32
# literal by its array's type, an integer, a pointer, an array, a struct and a floating value, a name that nothing declares;
# a cast of a wide literal keeps the trap's own words, and C17's u8 literal, a plain one, builds
check "C: the verbose trap's arguments as its const char * parameters, in clang 23's words: wide literals by their arrays, an integer, a pointer, an array, a struct, a floating value, a wide pointer moved, a cast of a wide literal, an undeclared name, and a u8 literal that builds (1.6.42)" "$(n=0; for body in 'int main(void) { __builtin_verbose_trap("c", L"wide"); return 0; }' 'int main(void) { __builtin_verbose_trap("c", u"x"); return 0; }' 'int main(void) { __builtin_verbose_trap("c", U"x"); return 0; }' 'int main(void) { __builtin_verbose_trap(L"cat", "m"); return 0; }' 'int main(void) { __builtin_verbose_trap("c", 5); return 0; }' '#include <stddef.h>\nconst wchar_t *w = L"x";\nint main(void) { __builtin_verbose_trap("c", w); return 0; }' 'const int iv[2] = { 1, 2 };\nint main(void) { __builtin_verbose_trap("c", iv); return 0; }' 'struct S { int a; };\nstruct S st;\nint main(void) { __builtin_verbose_trap("c", st); return 0; }' 'int main(void) { __builtin_verbose_trap("c", 1.5); return 0; }' 'int main(void) { __builtin_verbose_trap("c", L"ab" + 1); return 0; }' 'int main(void) { __builtin_verbose_trap("c", (const char *) L"x"); return 0; }' 'int main(void) { __builtin_verbose_trap("c", nosuch); return 0; }' 'int main(int argc, char **argv) { if (argc > 5) __builtin_verbose_trap(u8"c", "m"); return 0; }'; do n=$((n + 1)); printf '%b\n' "$body" > vta$n.c; o=$("$CICILI" -std=c17 -fsyntax-only vta$n.c 2>&1 | head -1); [ -n "$o" ] && echo "$o" || echo "vta$n.c: built"; done)" "vta1.c:1: error: incompatible pointer types passing 'int[5]' to parameter of type 'const char *' [-Wincompatible-pointer-types]
vta2.c:1: error: incompatible pointer types passing 'unsigned short[2]' to parameter of type 'const char *' [-Wincompatible-pointer-types]
vta3.c:1: error: incompatible pointer types passing 'unsigned int[2]' to parameter of type 'const char *' [-Wincompatible-pointer-types]
vta4.c:1: error: incompatible pointer types passing 'int[4]' to parameter of type 'const char *' [-Wincompatible-pointer-types]
vta5.c:1: error: incompatible integer to pointer conversion passing 'int' to parameter of type 'const char *' [-Wint-conversion]
vta6.c:3: error: incompatible pointer types passing 'const wchar_t *' (aka 'const int *') to parameter of type 'const char *' [-Wincompatible-pointer-types]
vta7.c:2: error: incompatible pointer types passing 'const int[2]' to parameter of type 'const char *' [-Wincompatible-pointer-types]
vta8.c:3: error: passing 'struct S' to parameter of incompatible type 'const char *'
vta9.c:1: error: passing 'double' to parameter of incompatible type 'const char *'
vta10.c:1: error: incompatible pointer types passing 'int *' to parameter of type 'const char *' [-Wincompatible-pointer-types]
vta11.c:1: error: argument to __builtin_verbose_trap must be a pointer to a constant string
vta12.c:1: error: use of undeclared identifier 'nosuch'
vta13.c: built"
# ... AND IN C++ (1.6.42) in clang++ 23's words, `cannot initialize a parameter of type 'const char *' with an lvalue of
# type 'const wchar_t[2]'', an lvalue or an rvalue, a class's `no viable conversion'; a null pointer constant passes, to
# the trap's own words; C++20's u8 literal is char8_t's and
# C++17's a plain one, which builds. Built with -c: C++'s -fsyntax-only stops after the reader
check "C++: the verbose trap's arguments as its const char * parameters, in clang++ 23's words: an integer, a wide pointer, an array, a class, a wide pointer moved, wide, UTF-8 and UTF-16 literals, a floating value, a bool, an undeclared name, an enumerator; 0 and nullptr pass to the trap's own words, and C++17's u8 literal builds (1.6.42)" "$(n=0; for body in 'int main() { __builtin_verbose_trap("c", 5); }' '#include <stddef.h>\nconst wchar_t *w = L"x";\nint main() { __builtin_verbose_trap("c", w); }' 'const int iv[2] = { 1, 2 };\nint main() { __builtin_verbose_trap("c", iv); }' 'struct S { int a; };\nS st;\nint main() { __builtin_verbose_trap("c", st); }' 'int main() { __builtin_verbose_trap("c", L"ab" + 1); }' 'int main() { __builtin_verbose_trap("c", L"x"); }' 'int main() { __builtin_verbose_trap("c", u8"x"); }' 'int main() { __builtin_verbose_trap("c", 1.5); }' 'int main() { __builtin_verbose_trap("c", false); }' 'int main() { __builtin_verbose_trap("c", nosuch); }' 'enum E { E1 = 1 };\nint main() { __builtin_verbose_trap("c", E1); }' 'int main() { __builtin_verbose_trap(u"c", "m"); }' 'int main() { __builtin_verbose_trap("c", 0); }' 'int main() { __builtin_verbose_trap("c", nullptr); }'; do n=$((n + 1)); printf '%b\n' "$body" > vtb$n.cpp; o=$("$ROOT/bin/cicilang++" -std=c++20 -c vtb$n.cpp -o vtb.o 2>&1 | head -1); [ -n "$o" ] && echo "$o" || echo "vtb$n.cpp: built"; done; o=$("$ROOT/bin/cicilang++" -std=c++17 -c vtb7.cpp -o vtb.o 2>&1 | head -1); [ -n "$o" ] && echo "$o" || echo "vtb7.cpp at C++17: built")" "vtb1.cpp:1: error: cannot initialize a parameter of type 'const char *' with an rvalue of type 'int'
vtb2.cpp:3: error: cannot initialize a parameter of type 'const char *' with an lvalue of type 'const wchar_t *'
vtb3.cpp:2: error: cannot initialize a parameter of type 'const char *' with an lvalue of type 'const int[2]'
vtb4.cpp:3: error: no viable conversion from 'S' to 'const char *'
vtb5.cpp:1: error: cannot initialize a parameter of type 'const char *' with an rvalue of type 'const wchar_t *'
vtb6.cpp:1: error: cannot initialize a parameter of type 'const char *' with an lvalue of type 'const wchar_t[2]'
vtb7.cpp:1: error: cannot initialize a parameter of type 'const char *' with an lvalue of type 'const char8_t[2]'
vtb8.cpp:1: error: cannot initialize a parameter of type 'const char *' with an rvalue of type 'double'
vtb9.cpp:1: error: cannot initialize a parameter of type 'const char *' with an rvalue of type 'bool'
vtb10.cpp:1: error: use of undeclared identifier 'nosuch'
vtb11.cpp:2: error: cannot initialize a parameter of type 'const char *' with an rvalue of type 'E'
vtb12.cpp:1: error: cannot initialize a parameter of type 'const char *' with an lvalue of type 'const char16_t[2]'
vtb13.cpp:1: error: argument to __builtin_verbose_trap must be a pointer to a constant string
vtb14.cpp:1: error: argument to __builtin_verbose_trap must be a pointer to a constant string
vtb7.cpp at C++17: built"
# C++: A HEADER OF THE PROGRAM'S OWN AS THE FILE'S RUN KEPT IT (1.6.42; cpp_live_units/2, cpp_kind_in/2): a clash in it and a
# second definition in it, or beside the file's, are refused at the header's line, the header named, in clang++ 23's words,
# one included in an `extern "C"' block too;
# a guarded header and a `#pragma once' one included twice, a header in a header, and a header's dead arms -- in a namespace
# and in an `extern "C"' block too -- build, as
# clang++'s do; an unguarded header included twice is refused
check "C++: a clash and a second definition in a header of the program's own, or beside the file's, refused at the header's line in clang++'s words, one in an extern \"C\" block too; guarded, #pragma once, nested headers and dead arms, a namespace's and an extern \"C\" block's among them, build; an unguarded header included twice refused (1.6.42)" "$(printf '#ifndef KH_H\n#define KH_H\nint f(int x);\nint f;\n#endif\n' > kh.h; printf '#include "kh.h"\nint main() { return 0; }\n' > kh.cpp; printf 'int f(int x) { return x; }\nint f(int y) { return y + 1; }\n' > rd.h; printf '#include "rd.h"\nint main() { return f(1); }\n' > rd.cpp; printf 'int t(void);\n' > kd.h; printf 'int t;\n#include "kd.h"\nint main() { return 0; }\n' > kd.cpp; printf 'int g(int x) { return x; }\n' > rd3.h; printf 'int g(int y) { return y; }\n#include "rd3.h"\nint main() { return g(1); }\n' > rd3.cpp; printf 'inline int nf(int x) { return x; }\n' > nh.h; printf '#include "nh.h"\n#include "nh.h"\nint main() { return nf(0); }\n' > nh.cpp; printf 'int ef(int x);\nint ef;\n' > ec.h; printf 'extern "C" {\n#include "ec.h"\n}\nint main() { return 0; }\n' > ec.cpp; for f in kh rd kd rd3 nh; do "$ROOT/bin/cicilang++" -c $f.cpp -o $f.o 2>&1 | grep error | head -1; done; "$ROOT/bin/cicilang++" -c ec.cpp -o ec.o 2>&1 | head -2; printf '#ifndef G_H\n#define G_H\ninline int gf(int x) { return x; }\nint gv = 3;\n#endif\n' > gh.h; printf '#include "gh.h"\n' > ggh.h; printf '#include "ggh.h"\n#include "gh.h"\n#include "ggh.h"\nint main() { return gf(gv) - 3; }\n' > gh.cpp; printf '#pragma once\ninline int pf(int x) { return x; }\n' > ph.h; printf '#include "ph.h"\n#include "ph.h"\nint main() { return pf(0); }\n' > ph.cpp; printf '#ifndef A_H\n#define A_H\n#if 0\nint af(int x) { return x + 1; }\n#else\nint af(int x) { return x; }\n#endif\n#endif\n' > ah.h; printf '#include "ah.h"\n#include "ah.h"\nint main() { return af(0); }\n' > ah.cpp; printf '#ifndef NS_H\n#define NS_H\nnamespace n {\n#if 0\nint t;\n#else\nint t(int x);\n#endif\n}\nextern "C" {\n#if 0\nint u;\n#else\nint u(int x);\n#endif\n}\n#endif\n' > nsh.h; printf '#include "nsh.h"\n#include "nsh.h"\nint n::t(int x) { return x; }\nextern "C" int u(int x) { return x; }\nint main() { return n::t(0) + u(0); }\n' > nsh.cpp; for f in gh ph ah nsh; do "$ROOT/bin/cicilang++" $f.cpp -o $f 2>&1 | head -1; ./$f; echo "$f: exit $?"; done)" "./kh.h:4: error: redefinition of 'f' as different kind of symbol
./rd.h:2: error: redefinition of 'f'
./kd.h:1: error: redefinition of 't' as different kind of symbol
./rd3.h:1: error: redefinition of 'g'
./nh.h:1: error: redefinition of 'nf'
In file included from ec.cpp:2:
./ec.h:2: error: redefinition of 'ef' as different kind of symbol
gh: exit 0
ph: exit 0
ah: exit 0
nsh: exit 0"
# C++: A CONST OBJECT WITH NO INITIALIZER (1.6.43; [dcl.init.general]/7; cpp_const_defaults/4, cpp_const_default/4): an
# object of a const scalar, pointer, enumeration or array of them type, of the file, a namespace or a block, static or not,
# is clang++'s `default initialization of an object of const type', and a constexpr one `constexpr variable must be
# initialized'; an extern declaration, a class with a user-provided default constructor or default member initializers and
# a pointer to const build, and so does a constexpr object of a class with a constexpr default constructor (1.6.45). Built with -c: C++'s -fsyntax-only stops after the reader
check "C++: a const object with no initializer in clang++'s words -- a scalar, an array, a const pointer, an enumeration, a static bool, a nested namespace's, a namespace's extern \"C\" block's, a second declarator, a constexpr one, a block's and a block's static constexpr -- and the forms beside them that build, a constexpr object of a class's constexpr default constructor among them (1.6.43, 1.6.45)" "$(n=0; for body in 'const int x;\nint main() { return 0; }' 'const int T[3];\nconst int T[] = { 1, 2, 3 };\nint main() { return T[1] - 2; }' 'int *const p;\nint main() { return 0; }' 'enum E { A };\nconst E e;\nint main() { return 0; }' 'static const bool b;\nint main() { return 0; }' 'namespace n { namespace m { const double d; } }\nint main() { return 0; }' 'const int y = 1, z;\nint main() { return y; }' 'constexpr int k;\nint main() { return 0; }' 'int main() {\n  const unsigned u;\n  return 0;\n}' 'int main() {\n  static constexpr int w;\n  return 0;\n}' 'extern const int ex;\nstruct Q { Q() {} int a; };\nconst Q qq;\nstruct R { int a = 1; };\nconst R rr;\nconst char *s;\nint main() { const Q lq; const R lr; return 0; }' 'namespace n { extern "C" { const int c; } }\nint main() { return 0; }' 'struct C { constexpr C() {} int v = 1; };\nconstexpr C c;\nint main() { constexpr C lc; return c.v + lc.v - 2; }'; do n=$((n + 1)); printf '%b\n' "$body" > cdi$n.cpp; o=$("$ROOT/bin/cicilang++" -c cdi$n.cpp -o cdi.o 2>&1 | head -1); [ -n "$o" ] && echo "$o" || echo "cdi$n.cpp: built"; done)" "cdi1.cpp:1: error: default initialization of an object of const type 'const int'
cdi2.cpp:1: error: default initialization of an object of const type 'const int[3]'
cdi3.cpp:1: error: default initialization of an object of const type 'int *const'
cdi4.cpp:2: error: default initialization of an object of const type 'const E'
cdi5.cpp:1: error: default initialization of an object of const type 'const bool'
cdi6.cpp:1: error: default initialization of an object of const type 'const double'
cdi7.cpp:1: error: default initialization of an object of const type 'const int'
cdi8.cpp:1: error: constexpr variable 'k' must be initialized by a constant expression
cdi9.cpp:2: error: default initialization of an object of const type 'const unsigned int'
cdi10.cpp:2: error: constexpr variable 'w' must be initialized by a constant expression
cdi11.cpp: built
cdi12.cpp:1: error: default initialization of an object of const type 'const int'
cdi13.cpp: built"
# C++: A CALL OF A FUNCTION THAT GCC'S `error' MARKS (1.6.44; cpp_error_attr_units/2, ir_error_attr_call/1) is refused in
# clang++ 23's words, the function named as its back end names it, by its demangled symbol: a free function, a static
# member, a member, a nested class's, a const member's, a namespace's, an anonymous namespace's, an overload, the
# parameters' canonical types, an ellipsis, a definition, an extern "C" function by its bare name and a (void) list; a
# call that clang++ makes an invoke, a call in a dead branch, an overload that the mark leaves out and the function's
# address build
check "C++: a call of a function that GCC's error attribute marks, in clang++'s words by its demangled name -- free, static, member, nested, const, namespace, anonymous namespace, overload, the parameters' canonical types, an ellipsis, a definition, extern \"C\", (void), an array -- and an invoke, a dead branch, the other overload and the address that build (1.6.44)" "$(printf '%s\n' 'void f() __attribute__((error("do not call f")));' 'int g(int x) __attribute__((error("no g")));' 'struct S { static void m() __attribute__((error("no m"))); void n(int) __attribute__((error("no n"))); struct B { void z() __attribute__((error("z"))); }; void c(int) const __attribute__((error("c"))); };' 'namespace q { void h() __attribute__((error("no h"))); }' 'void o(int) __attribute__((error("o int")));' 'inline void o(double) {}' 'enum E { E1 };' 'void t(const char *, int *, unsigned, long long, char *const, const int, S &, const S &, int (*)(int), bool, unsigned long, E, signed char, long double, short, const char *const *) __attribute__((error("t")));' 'void va(int, ...) __attribute__((error("va")));' '__attribute__((error("def"))) inline int df(int x) { return x; }' 'struct D { ~D() {} };' 'extern "C" void k(int) __attribute__((error("k")));' 'void fv(void) __attribute__((error("fv")));' 'void ar(int a[3]) __attribute__((error("ar")));' > eah.h
n=0; for c in 'if (argc > 5) f();' 'if (argc > 5) g(1);' 'if (argc > 5) S::m();' 'S s; if (argc > 5) s.n(2);' 'S::B b; if (argc > 5) b.z();' 'const S s; if (argc > 5) s.c(1);' 'if (argc > 5) q::h();' 'if (argc > 5) an();' 'if (argc > 5) o(1);' 'S s; if (argc > 5) t(0, 0, 0, 0, 0, 0, s, s, 0, 0, 0, E1, 0, 0, 0, 0);' 'if (argc > 5) va(1, 2.0);' 'if (argc > 5) df(2);' 'if (argc > 5) k(1);' 'if (argc > 5) fv();' 'int buf[3]; if (argc > 5) ar(buf);' 'if (argc > 5) o(1.0); if (0) f(); void (*p)() = &an; (void)p; D d; if (argc > 5) f();'; do n=$((n + 1)); { echo '#include "eah.h"'; echo 'namespace { void an() __attribute__((error("an"))); }'; echo 'int main(int argc, char **argv) {'; echo "  $c"; echo '  return 0;'; echo '}'; } > eat$n.cpp; o=$("$ROOT/bin/cicilang++" -c eat$n.cpp -o eat.o 2>&1 | head -1); [ -n "$o" ] && echo "$o" || echo "eat$n.cpp: built"; done)" "eat1.cpp:4: error: call to 'f()' declared with 'error' attribute: do not call f
eat2.cpp:4: error: call to 'g(int)' declared with 'error' attribute: no g
eat3.cpp:4: error: call to 'S::m()' declared with 'error' attribute: no m
eat4.cpp:4: error: call to 'S::n(int)' declared with 'error' attribute: no n
eat5.cpp:4: error: call to 'S::B::z()' declared with 'error' attribute: z
eat6.cpp:4: error: call to 'S::c(int) const' declared with 'error' attribute: c
eat7.cpp:4: error: call to 'q::h()' declared with 'error' attribute: no h
eat8.cpp:4: error: call to '(anonymous namespace)::an()' declared with 'error' attribute: an
eat9.cpp:4: error: call to 'o(int)' declared with 'error' attribute: o int
eat10.cpp:4: error: call to 't(char const*, int*, unsigned int, long long, char*, int, S&, S const&, int (*)(int), bool, unsigned long, E, signed char, long double, short, char const* const*)' declared with 'error' attribute: t
eat11.cpp:4: error: call to 'va(int, ...)' declared with 'error' attribute: va
eat12.cpp:4: error: call to 'df(int)' declared with 'error' attribute: def
eat13.cpp:4: error: call to 'k' declared with 'error' attribute: k
eat14.cpp:4: error: call to 'fv()' declared with 'error' attribute: fv
eat15.cpp:4: error: call to 'ar(int*)' declared with 'error' attribute: ar
eat16.cpp: built"
# C++: A NULL POINTER CONSTANT FOR AN ARRAY PARAMETER (1.6.44; [dcl.fct]/5, [conv.ptr]/1; cpp_null_to_pointer/2): an
# array parameter is a pointer, which `0' initializes -- `ar(0)' of `int ar(int a[3])' was `no matching function for
# call to 'ar''
check "C++: a literal 0 for an array parameter, of a bound, of none and of const characters, builds and runs as clang++'s (1.6.44)" "$(n=0; for b in 'int ar(int a[3]) { return a ? 1 : 0; }\nint main() { return ar(0); }' 'int ar(int a[]) { return a ? 1 : 0; }\nint main() { return ar(0) + ar(nullptr); }' 'int ar(const char a[4]) { return a ? 1 : 0; }\nint main() { return ar(0); }'; do n=$((n + 1)); printf '%b\n' "$b" > nap$n.cpp; o=$("$ROOT/bin/cicilang++" nap$n.cpp -o nap$n 2>&1 | head -1); if [ -n "$o" ]; then echo "$o"; else ./nap$n; echo "nap$n: exit $?"; fi; done)" "nap1: exit 0
nap2: exit 0
nap3: exit 0"
# C++: AN UNNAMED NAMESPACE IN A HEADER OF THE PROGRAM'S OWN (1.6.44; cpp_anon_ns_items/3): its using-directive stands
# after the header's #include too, so that a function, an object and a class of it are found in the file, as clang++
# finds them -- each was `use of undeclared identifier' where the file had no unnamed namespace of its own
check "C++: a function, an object and a class of an unnamed namespace in the program's own header are found in the file, and a declaration there defined in the file's own, as clang++ builds and runs them (1.6.44)" "$(n=0; for b in 'namespace { int an() { return 3; } }|an()' 'namespace { int av = 3; }|av' 'namespace { struct AS { int v = 3; }; }|AS().v' 'namespace { int an(); }|an()'; do n=$((n + 1)); h=${b%%|*}; u=${b#*|}; printf '%s\n' "$h" > anh$n.h; { echo "#include \"anh$n.h\""; [ $n = 4 ] && echo 'namespace { int an() { return 3; } }'; echo "int main() { return $u - 3; }"; } > anf$n.cpp; o=$("$ROOT/bin/cicilang++" anf$n.cpp -o anf$n 2>&1 | head -1); if [ -n "$o" ]; then echo "$o"; else ./anf$n; echo "anf$n: exit $?"; fi; done)" "anf1: exit 0
anf2: exit 0
anf3: exit 0
anf4: exit 0"
# THE OBJECT'S CPU IS CLANG'S (1.6.46, the owner's decision; module/ccl_llvm.cicili's ccl_ll_default_cpu, dr_cpu_flag/2): with
# no flag the triple's default CPU, with -march=native the host's CPU and features, with -march=NAME on x86 that CPU, the
# last flag winning -- each held to clang's own assembly on this box: a popcount and an unsigned int to double, whose
# instructions (popcnt, AVX-512's vcvtusi2sd, SSE2's cvtsi2sd) the CPU chooses. On x86 alone, where -march= names a CPU
check "the object's CPU is clang's: the triple's default with no flag, the host's on -march=native, a named one on -march=x86-64-v3, the last flag winning -- the instructions of a popcount and of an unsigned int to double as clang 23's on this box (1.6.46)" "$(case $(uname -m) in x86_64|amd64) printf 'double cv(unsigned u) { return u; }\nint pc(unsigned x) { return __builtin_popcount(x); }\n' > cpu.c; for fl in '' '-march=native' '-march=x86-64-v3' '-march=native -march=x86-64'; do "$CICILI" $fl -O2 -S cpu.c -o ours.s 2>&1 | head -1; echo "[$fl] popcnt $(grep -c popcnt ours.s) vcvtusi2sd $(grep -c vcvtusi2sd ours.s) cvtsi2sd $(grep -c '[^v]cvtsi2sd' ours.s)"; done ;; *) echo skip ;; esac)" "$(case $(uname -m) in x86_64|amd64) for fl in '' '-march=native' '-march=x86-64-v3' '-march=native -march=x86-64'; do clang $fl -O2 -S cpu.c -o clang.s; echo "[$fl] popcnt $(grep -c popcnt clang.s) vcvtusi2sd $(grep -c vcvtusi2sd clang.s) cvtsi2sd $(grep -c '[^v]cvtsi2sd' clang.s)"; done ;; *) echo skip ;; esac)"
# ... AND EACH TRIPLE'S DEFAULT CPU IS CLANG'S (1.6.46; ccl_ll_default_cpu and its helpers in module/ccl_llvm.cicili):
# nineteen triples that dr_set_target/1 takes, each branch of clang 23's table and its bounds among them, built -O2 -S
# with --target and held to clang's own assembly by the instructions that the CPU chooses for floor, a popcount, a loop
# of absolute values, an atomic add, a dot product of unsigned and signed bytes and a zero double -- SSE4.1's roundsd,
# POPCNT's popcnt, SSSE3's pabsd, AVX2's v forms, LSE's ldadd, the dot product's udot and i8mm's usdot, and an Apple
# CPU's fmov of a zero; on Linux clang's outline atomics off, a helper's call that clang 23 makes there and this
# compiler does not
cpu_counts() { awk '{ m = $1; sub(/\..*/, "", m) } m ~ /^popcnt/ { m = "popcnt" } m ~ /^ldadd/ { m = "ldadd" } { c[m]++ } END { n = split("popcnt roundsd vroundsd pabsd vpabsd ldadd ldaxr sdot udot usdot movi fmov", k, " "); s = ""; for (i = 1; i <= n; i++) if (c[k[i]]) s = s " " k[i] "=" c[k[i]]; print s }' "$1"; }
cpu_triples="x86_64-linux-gnu x86_64-apple-macosx10.11 x86_64-apple-macosx10.12 x86_64-apple-macosx12 x86_64-unknown-macosx12 x86_64-apple-darwin15 x86_64-apple-darwin16 x86_64-apple-driverkit x86_64h-apple-macosx12 aarch64-linux-gnu arm64-apple-macos arm64-apple-ios aarch64-apple-ios arm64e-apple-ios arm64-apple-xros arm64_32-apple-watchos arm64-apple-watchos arm64-apple-ios-simulator arm64-apple-ios14-macabi"
check "each triple's default CPU is clang's: nineteen triples, a branch of clang 23's table each, the instructions of floor, a popcount, absolute values, an atomic add, a dot product and a zero as clang 23's (1.6.46)" "$(printf '%s\n' 'double floor(double);' 'double fl(double x) { return floor(x); }' 'int pc(unsigned x) { return __builtin_popcount(x); }' 'void ab(int *a) { for (int i = 0; i < 16; i++) a[i] = a[i] < 0 ? -a[i] : a[i]; }' 'int at(int *p) { return __atomic_fetch_add(p, 1, __ATOMIC_SEQ_CST); }' 'int ud(unsigned char *a, signed char *b) { int s = 0; for (int i = 0; i < 64; i++) s += a[i] * b[i]; return s; }' 'double zf(void) { return 0.0; }' > cpus.c; for t in $cpu_triples; do rm -f ours.s; "$CICILI" --target=$t -O2 -S cpus.c -o ours.s 2>&1 | head -1; echo "$t:$(cpu_counts ours.s)"; done)" "$(for t in $cpu_triples; do ex=; case $t in *linux*) ex=-mno-outline-atomics ;; esac; clang --target=$t $ex -O2 -S cpus.c -o clang.s 2>/dev/null; echo "$t:$(cpu_counts clang.s)"; done)"
# ... AND A CPU FLAG BESIDE --target IS READ BY THE TRIPLE'S ARCHITECTURE, NOT THE HOST'S (1.6.46; dr_cpu_x86/0):
# -mcpu= names the CPU on aarch64 and -march= on x86_64, whatever the box is
check "a CPU flag beside --target is read by the triple's architecture: -mcpu=apple-m1 on aarch64 Linux and -march=x86-64-v3 on x86_64 Linux, the instructions as clang 23's (1.6.46)" "$(for tf in 'aarch64-linux-gnu -mcpu=apple-m1' 'x86_64-linux-gnu -march=x86-64-v3'; do set -- $tf; rm -f ours.s; "$CICILI" --target=$1 $2 -O2 -S cpus.c -o ours.s 2>&1 | head -1; echo "$tf:$(cpu_counts ours.s)"; done)" "$(for tf in 'aarch64-linux-gnu -mcpu=apple-m1' 'x86_64-linux-gnu -march=x86-64-v3'; do set -- $tf; ex=; case $1 in aarch64-*linux*) ex=-mno-outline-atomics ;; esac; clang --target=$1 $2 $ex -O2 -S cpus.c -o clang.s 2>/dev/null; echo "$tf:$(cpu_counts clang.s)"; done)"
# CLANG'S LIBRARY BUILTINS (1.6.47; ccl_lib_builtin/3, ir_call/4's clause in C, cpp_builtin_call/3 and cpp_lib_arg_count/2
# in C++): a call of one gives its prototype's count of arguments, and one taken as a value is refused, each in clang's and
# clang++'s words -- C refused every one as `call to undeclared function', and C++ built a wrong count from 0.117 on
check "a library builtin's wrong count of arguments, too few, too many and too few for an ellipsis, and one taken as a value, are refused in clang's and clang++'s words (1.6.47)" "$(n=0; for b in 'int main(void) { return (int) __builtin_strlen(); }' 'int main(void) { char a[4]; __builtin_memcpy(a, "x", 2, 3); return a[0]; }' 'int main(void) { return __builtin_printf(); }' 'int main(void) { char b[8]; return __builtin_snprintf(b); }' 'int main(void) { return (int) __builtin_floor(); }' 'int main(void) { return (int) __builtin_fabs(1.0, 2.0); }' 'int main(void) { return __builtin_memcpy != 0; }'; do n=$((n + 1)); printf '%s\n' "$b" > lbr$n.c; cp lbr$n.c lbr$n.cpp; echo "lbr$n.c $("$CICILI" -c lbr$n.c -o lbr$n.o 2>&1 | grep -m1 'error' | sed 's/^[^ ]* //')"; echo "lbr$n.cpp $("$ROOT/bin/cicilang++" -c lbr$n.cpp -o lbr$n.o 2>&1 | grep -m1 'error' | sed 's/^[^ ]* //')"; done)" "$(n=0; while [ $n -lt 7 ]; do n=$((n + 1)); echo "lbr$n.c $(clang -fsyntax-only lbr$n.c 2>&1 | grep -m1 'error' | sed 's/^[^ ]* //')"; echo "lbr$n.cpp $(clang++ -fsyntax-only lbr$n.cpp 2>&1 | grep -m1 'error' | sed 's/^[^ ]* //')"; done)"
# ... AND ONE BESIDE ITS HEADER'S OWN DECLARATION IS THE SAME FUNCTION, and `__builtin_abort()' ends its path: a program that
# calls memcpy and __builtin_memcpy, floor and __builtin_floor, strlen, strdup, isnormal and fabs through both, as C and as
# C++, one that frees on one path and aborts on the other, its block given to no one there, and one that declares a
# builtin's name, which stays the builtin -- each run as clang's
check "a library builtin beside its header's declaration is that function, __builtin_abort() ends its path and a declared builtin is the builtin, as C and as C++, each run as clang's and clang++'s (1.6.47)" "$(printf '%s\n' '#include <stdio.h>' '#include <string.h>' '#include <math.h>' '#include <stdlib.h>' 'static double calls;' 'double myfloor(double x) { calls += 1; return floor(x); }' 'int main(int argc, char **argv) {' '  (void) argv; double x = argc + 0.5; char a[8], b[8] = "hey";' '  memcpy(a, b, 4); __builtin_memcpy(a + 1, b, 2);' '  printf("%s %g %g %d %d\n", a, __builtin_floor(x) + myfloor(x), fabs(-x) + __builtin_fabs(-x), __builtin_isnormal(x), (int) calls);' '  printf("%zu %zu %d\n", strlen(a), __builtin_strlen(a), __builtin_strcmp(a, "hhe") == 0);' '  char *d = __builtin_strdup(a); printf("%s\n", d); free(d); return 0; }' > lbh.c; cp lbh.c lbh.cpp; printf '%s\n' 'static int f(int c) { char *p = (char *) __builtin_malloc(8); if (c > 1) __builtin_abort(); else __builtin_free(p); return 1; }' 'int main(int argc, char **argv) { (void) argv; __builtin_printf("%d\n", f(1)); return f(argc); }' > lba.c; cp lba.c lba.cpp; printf '%s\n' 'unsigned long __builtin_strlen(const char *);' 'int main(void) { return (int) __builtin_strlen("abc"); }' > lbd.c; cp lbd.c lbd.cpp; for f in lbh.c lbh.cpp lba.c lba.cpp lbd.c lbd.cpp; do case $f in *.c) cc="$CICILI" ;; *) cc="$ROOT/bin/cicilang++" ;; esac; o=$("$cc" $f -o ${f%%.*}.${f##*.}.bin 2>&1 | head -1); if [ -n "$o" ]; then echo "$o"; else for a in '' x; do ( ./${f%%.*}.${f##*.}.bin $a > lbo.txt 2>&1; echo $? > lbs.txt ) 2> /dev/null; r=$(cat lbs.txt); echo "$f [$a]: $(tr '\n' ' ' < lbo.txt)exit $r"; done; fi; done)" "$(for f in lbh.c lbh.cpp lba.c lba.cpp lbd.c lbd.cpp; do case $f in *.c) cc=clang ;; *) cc=clang++ ;; esac; $cc -w $f -o ${f%%.*}.${f##*.}.ref -lm; for a in '' x; do ( ./${f%%.*}.${f##*.}.ref $a > lbo.txt 2>&1; echo $? > lbs.txt ) 2> /dev/null; r=$(cat lbs.txt); echo "$f [$a]: $(tr '\n' ' ' < lbo.txt)exit $r"; done; done)"
# ... AND THE MATH FUNCTIONS THAT CLANG 23 LOWERS TO LLVM'S INTRINSICS WHATEVER ERRNO IS ARE THOSE INTRINSICS (ir_lib_intrinsic/3):
# fabs, copysign, floor, ceil, trunc, rint, nearbyint, round, roundeven, fmin, fmax and fma, each by its floating type -- the
# names that the IR calls, as clang's -O0 IR calls them, on x86_64 and aarch64 Linux and on Apple's arm64; and the block of
# `__builtin_abort()' ends there, LLVM's `unreachable' after it, as clang's
check "the math builtins that clang lowers to LLVM's intrinsics are those intrinsics, by each floating type, on three machines, as clang 23's IR names them (1.6.47)" "$(printf '%s\n' 'double d(double x, double y) { return __builtin_fabs(x) + __builtin_copysign(x, y) + __builtin_floor(x) + __builtin_ceil(x) + __builtin_trunc(x) + __builtin_rint(x) + __builtin_nearbyint(x) + __builtin_round(x) + __builtin_roundeven(x) + __builtin_fmin(x, y) + __builtin_fmax(x, y) + __builtin_fma(x, y, x) + __builtin_sqrt(x); }' 'float f(float x) { return __builtin_floorf(x) + __builtin_fmaxf(x, 1.0f); }' 'long double l(long double x) { return __builtin_fabsl(x) + __builtin_fmal(x, x, x) + __builtin_truncl(x); }' 'void g(void) { __builtin_abort(); }' > lbi.c; for t in x86_64-linux-gnu aarch64-linux-gnu arm64-apple-macos; do rm -f lbi.ll; "$CICILI" --target=$t -S -emit-llvm lbi.c -o lbi.ll 2>&1 | head -1; echo "$t: $(grep -o '@llvm\.\(fabs\|copysign\|floor\|ceil\|trunc\|rint\|nearbyint\|round\|roundeven\|minnum\|maxnum\|fma\)\.[a-z0-9]*(' lbi.ll | sort -u | tr '\n' ' ')unreachable $(grep -c '^ *unreachable' lbi.ll)"; done)" "$(for t in x86_64-linux-gnu aarch64-linux-gnu arm64-apple-macos; do clang --target=$t -O0 -S -emit-llvm lbi.c -o lbi.ref.ll; echo "$t: $(grep -o '@llvm\.\(fabs\|copysign\|floor\|ceil\|trunc\|rint\|nearbyint\|round\|roundeven\|minnum\|maxnum\|fma\)\.[a-z0-9]*(' lbi.ref.ll | sort -u | tr '\n' ' ')unreachable $(grep -c '^ *unreachable' lbi.ref.ll)"; done)"
# __builtin_alloca_with_align's alignment is a constant power of 2 in bits, 8 or more, else clang's words (1.6.54;
# ir_alloca_align/2): `argument to '__builtin_alloca_with_align' must be a constant integer', `requested alignment is not a
# power of 2', `requested alignment must be 8 or greater', and a call of one argument `too few arguments to function call'
check "__builtin_alloca_with_align's alignment that is no constant, no power of 2 or less than 8, and too few arguments, are clang's words (1.6.54)" "$(n=0; for b in 'int main(int c, char **v) { char *p = (char *) __builtin_alloca_with_align(8, c); return p != 0; }' 'int main(void) { char *p = (char *) __builtin_alloca_with_align(8, 12); return p != 0; }' 'int main(void) { char *p = (char *) __builtin_alloca_with_align(8, 4); return p != 0; }' 'int main(void) { char *p = (char *) __builtin_alloca_with_align(8); return p != 0; }'; do n=$((n + 1)); printf '%s\n' "$b" > awa$n.c; echo "awa$n: $("$CICILI" -c awa$n.c -o awa$n.o 2>&1 | grep -m1 'error' | sed 's/^[^ ]* //')"; done)" "$(n=0; while [ $n -lt 4 ]; do n=$((n + 1)); echo "awa$n: $(clang -fsyntax-only awa$n.c 2>&1 | grep -m1 'error' | sed 's/^[^ ]* //')"; done)"
# THE CPU FLAGS AS CLANG READS THEM (1.6.48; dr_cpu_flags/2, dr_arm_arch/2, the module's `--features='): on x86 each -mcpu= is
# clang's `unsupported option '-mcpu=' for target T', the triple as the command names it or the host's; on aarch64 an
# architecture that clang 23 does not take, an x86 CPU's name among them, is `unsupported argument A to option '-march='',
# and `native' on a triple of another architecture than the host's names the host's CPU so; an unknown triple stops the
# build after its error, as clang's -- each as clang 23's words from `error:' on, and the build stopped
check "a CPU flag that clang 23 refuses is refused in its words, -mcpu= on x86 once for each, an aarch64 architecture it does not take, native on another architecture's triple, and an unknown triple, and the build stops there (1.6.48)" "$(printf 'int x;\n' > cpf.c; case $(uname -m) in x86_64|amd64) nat='--target=aarch64-linux-gnu -march=native|--target=aarch64-linux-gnu -mcpu=native' ;; *) nat='' ;; esac; IFS='|'; for f in "-mcpu=skylake" "-mcpu=a -mcpu=b" "--target=x86_64-linux-gnu -mcpu=x" "--target=x86_64-apple-macos12 -mcpu=x" "--target=aarch64-linux-gnu -march=armv8.10-a" "--target=aarch64-linux-gnu -march=x86-64" "--target=aarch64-linux-gnu -march=armv8.2-a -march=nosuch" "--target=nosuch-x" $nat; do IFS=' '; rm -f cpf.o; echo "[$f] $("$CICILI" $f -c cpf.c -o cpf.o 2>&1 | grep 'error:' | sed 's/^.*error: /error: /' | tr '\n' '|')$([ -f cpf.o ] && echo built)"; IFS='|'; done; IFS=' ')" "$(case $(uname -m) in x86_64|amd64) nat='--target=aarch64-linux-gnu -march=native|--target=aarch64-linux-gnu -mcpu=native' ;; *) nat='' ;; esac; IFS='|'; for f in "-mcpu=skylake" "-mcpu=a -mcpu=b" "--target=x86_64-linux-gnu -mcpu=x" "--target=x86_64-apple-macos12 -mcpu=x" "--target=aarch64-linux-gnu -march=armv8.10-a" "--target=aarch64-linux-gnu -march=x86-64" "--target=aarch64-linux-gnu -march=armv8.2-a -march=nosuch" "--target=nosuch-x" $nat; do IFS=' '; rm -f cpf.ref.o; echo "[$f] $(clang $f -c cpf.c -o cpf.ref.o 2>&1 | grep 'error:' | sed 's/^.*error: /error: /' | tr '\n' '|')$([ -f cpf.ref.o ] && echo built)"; IFS='|'; done; IFS=' ')"
# ... AND ON AARCH64 -march= GIVES THE ARCHITECTURE'S FEATURES, CLANG 23'S, and -mcpu= the CPU beside them: the instructions
# that the features choose -- LSE's ldadd, the dot products' sdot, udot and i8mm's usdot, an Apple CPU's fmov of a zero --
# with no flag, at six architectures, a CPU and an architecture together, a CPU alone, and on Apple's macOS and iOS, each
# as clang 23's assembly, its outline atomics off on Linux; and an extension after `+' is refused by name
check "on aarch64 -march= gives clang 23's features of the architecture and -mcpu= the CPU beside them, as clang's assembly, and an extension after + is refused by name (1.6.48)" "$(printf '%s\n' 'int at(int *p) { return __atomic_fetch_add(p, 1, __ATOMIC_SEQ_CST); }' 'int sd(signed char *a, signed char *b) { int s = 0; for (int i = 0; i < 64; i++) s += a[i] * b[i]; return s; }' 'int ud(unsigned char *a, signed char *b) { int s = 0; for (int i = 0; i < 64; i++) s += a[i] * b[i]; return s; }' 'double zf(void) { return 0.0; }' > arf.c; IFS='|'; for f in "--target=aarch64-linux-gnu" "--target=aarch64-linux-gnu -march=armv8-a" "--target=aarch64-linux-gnu -march=armv8.1-a" "--target=aarch64-linux-gnu -march=armv8.4-a" "--target=aarch64-linux-gnu -march=armv8.6-a" "--target=aarch64-linux-gnu -march=armv9.2-a" "--target=aarch64-linux-gnu -march=armv8-r" "--target=aarch64-linux-gnu -mcpu=cortex-a72 -march=armv8.2-a" "--target=aarch64-linux-gnu -march=armv8.2-a -mcpu=cortex-a72" "--target=aarch64-linux-gnu -mcpu=neoverse-n1" "--target=arm64-apple-macos -march=armv8.2-a" "--target=arm64-apple-ios -march=armv8.6-a"; do IFS=' '; rm -f arf.s; "$CICILI" $f -O2 -S arf.c -o arf.s 2>&1 | grep 'error' | head -1; echo "[$f]$(cpu_counts arf.s)"; IFS='|'; done; IFS=' '; for f in "-march=armv8.2-a+crypto" "-mcpu=cortex-a72+crypto"; do "$CICILI" --target=aarch64-linux-gnu $f -c arf.c -o arf.o 2>&1 | grep 'error:' | sed 's/^.*error: /error: /'; done)" "$(IFS='|'; for f in "--target=aarch64-linux-gnu" "--target=aarch64-linux-gnu -march=armv8-a" "--target=aarch64-linux-gnu -march=armv8.1-a" "--target=aarch64-linux-gnu -march=armv8.4-a" "--target=aarch64-linux-gnu -march=armv8.6-a" "--target=aarch64-linux-gnu -march=armv9.2-a" "--target=aarch64-linux-gnu -march=armv8-r" "--target=aarch64-linux-gnu -mcpu=cortex-a72 -march=armv8.2-a" "--target=aarch64-linux-gnu -march=armv8.2-a -mcpu=cortex-a72" "--target=aarch64-linux-gnu -mcpu=neoverse-n1" "--target=arm64-apple-macos -march=armv8.2-a" "--target=arm64-apple-ios -march=armv8.6-a"; do IFS=' '; ex=; case $f in *linux*) ex=-mno-outline-atomics ;; esac; clang $f $ex -O2 -S arf.c -o arf.ref.s 2>/dev/null; echo "[$f]$(cpu_counts arf.ref.s)"; IFS='|'; done; IFS=' ')
error: not lowered yet: an extension of -march=armv8.2-a+crypto
error: not lowered yet: an extension of -mcpu=cortex-a72+crypto"
# C++: AN RVALUE FOR A NON-CONST LVALUE REFERENCE PARAMETER MISFITS (1.6.49; [dcl.init.ref]/5, cpp_rvalue_lref_pair/2 in
# cpp_int_ptr_misfit/2): a prvalue or an xvalue of a scalar, a pointer or an array type for `int &', `int *&' or `int (&)[3]'
# -- a literal, a call's value, an xvalue by a cast -- is clang++'s `no matching function for call to 'r''; each built, the
# reference bound to a temporary, and the array's met LLVM's parser
check "C++: an rvalue for a non-const lvalue reference parameter, a literal, a call's value, an xvalue, for a pointer's and an array's reference, is clang++'s no matching function (1.6.49)" "$(n=0; for b in 'void r(int &x) { x = 1; }\nint main() { r(0); return 0; }' 'int g() { return 2; }\nvoid r(int &x) { x = 1; }\nint main() { r(g()); return 0; }' 'void r(int *&p) { p = 0; }\nint main() { r(0); return 0; }' 'void r(int (&a)[3]) { a[0] = 1; }\nint main() { r(0); return 0; }' 'void r(int &x) { x = 1; }\nint main() { int a = 0; r(static_cast<int &&>(a)); return a; }' 'void r(int &x) { x = 1; }\nint main() { r(static_cast<int &&>(0)); return 0; }' 'void r(volatile int &x) { x = 1; }\nint main() { r(1 + 2); return 0; }'; do n=$((n + 1)); printf '%b\n' "$b" > lrv$n.cpp; echo "lrv$n: $("$ROOT/bin/cicilang++" -c lrv$n.cpp -o lrv$n.o 2>&1 | grep -m1 'error' | sed 's/^[^ ]* //')"; done)" "$(n=0; while [ $n -lt 7 ]; do n=$((n + 1)); echo "lrv$n: $(clang++ -fsyntax-only lrv$n.cpp 2>&1 | grep -m1 'error' | sed 's/^[^ ]* //')"; done)"
# ... AND AN LVALUE OF EVERY FORM BINDS IT STILL, a const reference takes the rvalue, and an overload by value takes it where
# the reference cannot: a name, a reference's call, an element, a member through `.' and `->', a dereference, a conditional,
# an assignment, a prefix step, parentheses, an operator's reference result, a cast to the reference, a reference's name, an
# rvalue reference's name, a class's prvalue through its conversion to `int &'; and a const reference to an array and to a
# pointer takes an rvalue -- built and run as clang++'s
check "C++: an lvalue of every form binds a non-const lvalue reference still, a const one takes an rvalue, and the overload by value takes it beside the reference's, run as clang++'s (1.6.49)" "$(printf '%s\n' 'extern "C" int printf(const char *, ...);' 'struct S { int x; int *p; int a[3]; int &self() { return x; } };' 'struct V { int d[3]; int &operator[](int i) { return d[i]; } int *begin() { return d; } int &back() { return d[2]; } };' 'struct It { int *q; int &operator*() { return *q; } };' 'int g;' 'int &get() { return g; }' 'void r(int &x) { x += 1; }' 'void rp(int *&p) { (void) p; }' 'void ra(int (&a)[3]) { a[0] += 1; }' 'void rc(const int &x) { g += x; }' 'void rv(int x) { g += x; }' 'void rv(int &x) { x += 100; }' 'void rc3(const int (&a)[3]) { g += a[1]; }' 'void rpc(int *const &q) { g += q == 0; }' 'struct W { int v; operator int &() { return v; } };' 'int main(int argc, char **argv) {' '  (void) argv; int x = 0, arr[3] = {0, 0, 0}, *p = &x; S s{0, &x, {0, 0, 0}}; S *ps = &s; V v{{0, 0, 0}}; It it{&arr[2]};' '  r(x); r(get()); r(arr[1]); r(s.x); r(ps->x); r(*p); r(argc > 5 ? x : g); r(x = 3); r(++x); r((x)); r(v[0]); r(v.back());' '  r(*v.begin()); r(*it); r(s.self()); rp(p); rp(s.p); ra(arr); ra(s.a); r(*&x); r(static_cast<int &>(x));' '  int &ref = x; r(ref); int &&rr = 5; r(rr); rc(7); rc(x + 1); rv(2); rc3({1, 2, 3}); rpc(0); rpc(nullptr); r(W{4});' '  printf("%d %d %d %d %d %d %d %d\n", x, g, arr[1], arr[2], s.x, v.d[0], s.a[0], rr); return 0; }' > lvf.cpp; "$ROOT/bin/cicilang++" lvf.cpp -o lvf 2>&1 | head -1; ./lvf; echo "exit $?")" "$(clang++ -w lvf.cpp -o lvf.ref && ./lvf.ref; echo "exit $?")"
# C++: A CONST OBJECT OF A CLASS THAT IS NOT CONST-DEFAULT-CONSTRUCTIBLE, WITH NO INITIALIZER (1.6.50; [dcl.init.general]/7;
# cpp_const_class_default/3, cpp_const_constructible/1): clang++'s `default initialization of an object of const type 'const
# P' without a user-provided default constructor' at the file, in a namespace and in a block, static or not, `constexpr'
# among them, of a plain struct, of a class whose `= default' constructor is no user's, of a member's or a base's class, of
# a template's instance, and an array's words for an array; and the forms that build -- a user-provided constructor, one
# defined outside its class and one of default arguments, default member initializers, an empty class, a member's and a
# base's class that are so, an anonymous union and an anonymous struct with one, a polymorphic class, an extern
# declaration, a braced initializer, a const member of an aggregate -- each as clang++ 23 says or builds it
check "C++: a const object of a class that is not const-default-constructible, with no initializer, is clang++'s words at the file, in a namespace and in a block, of a plain struct, a defaulted constructor, a member's, a base's and an instance's class and an array, and the const-default-constructible forms build (1.6.50)" "$(n=0; for b in 'struct P { int a; };\nconst P pp;\nint main() { return 0; }' 'struct Q { int a = 1; };\nconst Q q;\nint main() { return q.a - 1; }' 'struct R { R() {} int a; };\nconst R r;\nint main() { return 0; }' 'struct D { D() = default; int a; };\nconst D d;\nint main() { return 0; }' 'struct E {};\nconst E e;\nint main() { return 0; }' 'struct Q { int a = 1; };\nstruct M { Q q; };\nconst M m;\nint main() { return m.q.a - 1; }' 'struct P { int a; };\nstruct N { P p; };\nconst N n;\nint main() { return 0; }' 'struct Q { int a = 1; };\nstruct B : Q {};\nconst B b;\nint main() { return b.a - 1; }' 'struct P { int a; };\nstruct B2 : P {};\nconst B2 b2;\nint main() { return 0; }' 'struct U { union { int x = 1; int y; }; };\nconst U u;\nint main() { return u.x - 1; }' 'struct P { int a; };\nint main() { static const P sp; const P lp; return 0; }' 'struct P { int a; };\nnamespace ns { const P np; }\nint main() { return 0; }' 'struct V { virtual int f() { return a; } int a = 0; };\nconst V v;\nint main() { return v.a; }' 'struct S2 { int a; S2(int x = 0) : a(x) {} };\nconst S2 s2;\nint main() { return s2.a; }' 'struct P { int a; };\nextern const P ep;\nint main() { return 0; }' 'template <class T> struct TT { T a; };\nconst TT<int> tt;\nint main() { return 0; }' 'struct P { int a; };\nconst P arr[2];\nint main() { return 0; }' 'struct W { int a = 1; int b; };\nconst W w;\nint main() { return 0; }' 'struct P { int a; };\nconstexpr P cp;\nint main() { return 0; }' 'struct Q { int a = 1; };\nconstexpr Q cq;\nint main() { return cq.a - 1; }' 'struct R { R(); int a; };\nR::R() : a(2) {}\nconst R r;\nint main() { return r.a - 2; }' 'struct P { int a; };\nstruct C2 { const P p; };\nint main() { C2 c{{1}}; return c.p.a - 1; }' 'struct P { int a; };\nint main() { const P lp{}; const P lq = {}; return lp.a + lq.a; }' 'union X { int a; int b; };\nconst X ux;\nint main() { return 0; }' 'struct P { int a; };\ntypedef P PT;\nconst PT pt;\nint main() { return 0; }' 'struct A { struct { int x = 1; }; };\nconst A an;\nint main() { return an.x - 1; }' 'template <class T> struct TQ { T a = 1; };\nconst TQ<int> tq;\nint main() { return tq.a - 1; }'; do n=$((n + 1)); printf '%b\n' "$b" > ccd$n.cpp; o=$("$ROOT/bin/cicilang++" -c ccd$n.cpp -o ccd$n.o 2>&1 | grep -m1 'error' | sed 's/^[^ ]* //'); echo "ccd$n: ${o:-builds}"; done)" "$(n=0; while [ $n -lt 27 ]; do n=$((n + 1)); o=$(clang++ -std=c++17 -fsyntax-only ccd$n.cpp 2>&1 | grep -m1 'error' | sed 's/^[^ ]* //'); echo "ccd$n: ${o:-builds}"; done)"
# C++: A MEMBER FUNCTION'S RVALUE FOR A NON-CONST LVALUE REFERENCE (1.6.51; [dcl.init.ref]/5; cpp_member_lref_check/4,
# cpp_lref_misfit/4): a prvalue or an xvalue for the chosen member's `int &' or `int *&' through `.', `->', a static's
# qualified call and a member's own call is clang++'s `non-const lvalue reference to type 'int' cannot bind to a temporary
# of type 'int'', and where the class has more members of the name `no matching member function for call to 'm''; each
# built
check "C++: a member function's rvalue for a non-const lvalue reference, through a dot, an arrow, a static's qualified call and a member's own call, is clang++'s words, and an overload set's no matching member (1.6.51)" "$(n=0; for b in 'struct S { void m(int &x) { x = 1; } };\nint main() { S s; s.m(0); return 0; }' 'int g() { return 1; }\nstruct S { void m(int &x) { x = 1; } };\nint main() { S s; s.m(g()); return 0; }' 'struct S { void m(int &x) { x = 1; } };\nint main() { S s; int a = 0; s.m(static_cast<int &&>(a)); return 0; }' 'struct S { void m(int *&p) { p = 0; } };\nint main() { S s; s.m(0); return 0; }' 'struct S { void m(int &x) { x = 1; } };\nint main() { S *p = new S; p->m(2); delete p; return 0; }' 'struct S { void m(int &x) { x = 1; } void m(int &x, int y) { x = y; } };\nint main() { S s; s.m(0); return 0; }' 'struct S { static void m(int &x) { x = 1; } };\nint main() { S::m(0); return 0; }' 'struct S { void m(int &x) { x = 1; } void n() { m(3); } };\nint main() { S s; s.n(); return 0; }'; do n=$((n + 1)); printf '%b\n' "$b" > mrv$n.cpp; echo "mrv$n: $("$ROOT/bin/cicilang++" -c mrv$n.cpp -o mrv$n.o 2>&1 | grep -m1 'error' | sed 's/^[^ ]* //')"; done)" "$(n=0; while [ $n -lt 8 ]; do n=$((n + 1)); echo "mrv$n: $(clang++ -fsyntax-only mrv$n.cpp 2>&1 | grep -m1 'error' | sed 's/^[^ ]* //')"; done)"
# ... AND AN OVERLOAD BY VALUE BESIDE THE REFERENCE TAKES THE RVALUE, a const reference binds it, and an lvalue binds the
# reference, run as clang++'s
check "C++: a member overload by value takes the rvalue beside the reference, a const reference binds it and an lvalue the reference, run as clang++'s (1.6.51)" "$(printf '%s\n' 'extern "C" int printf(const char *, ...);' 'struct S { void m(int x) { printf("v%d\n", x); } void m(int &x) { printf("r%d\n", x); } void k(long x) { printf("l%ld\n", x); } void k(int &x) { printf("ri%d\n", x); } };' 'struct T { void c(const int &x) { printf("c%d\n", x); } };' 'int main() { S s; s.m(0); s.k(1); S *p = &s; p->m(2); int a = 3; s.k(a); T t; t.c(5); return 0; }' > mrb.cpp; "$ROOT/bin/cicilang++" mrb.cpp -o mrb 2>&1 | head -1; ./mrb; echo "exit $?")" "$(clang++ -w mrb.cpp -o mrb.ref && ./mrb.ref; echo "exit $?")"
# ... AND AN LVALUE OF ANOTHER TYPE OR OF MORE QUALIFIERS (1.6.51; [dcl.init.ref]/5; cpp_lvalue_lref_pair/2,
# cpp_lvalue_lref_kind/3, cpp_lref_drops_cv/3): a free function's reference is clang++'s `no matching function for call to
# 'r'', a member's its words of the kind -- `cannot bind to a value of unrelated type', `drops 'const' qualifier', `drops
# 'const volatile' qualifiers', an array's `could not bind to an lvalue', a pointer's `not permitted due to incompatible
# qualifiers', a volatile reference's `volatile lvalue reference' -- and an overload set's no matching member; and an rvalue
# for a `const volatile int &' is a free function's no matching function; each built
check "C++: an lvalue of another type or of more qualifiers for an lvalue reference, of a free function and of a member, and an rvalue for a volatile one, are clang++'s words of their kind (1.6.51)" "$(n=0; for b in 'void r(double &x) { x = 1; }\nint main() { int a = 0; r(a); return a; }' 'void r(long long &x) { x = 1; }\nint main() { long a = 0; r(a); return 0; }' 'void r(int &x) { x = 1; }\nint main() { const int a = 0; r(a); return 0; }' 'enum E { e0 };\nvoid r(int &x) { x = 1; }\nint main() { E a = e0; r(a); return 0; }' 'void r(const int *&p) { p = 0; }\nint main() { int *a = 0; r(a); return 0; }' 'void r(char (&s)[4]) { s[0] = 0; }\nint main() { r("abc"); return 0; }' 'void r(int (&a)[3]) { }\nint main() { int x[4] = {0}; r(x); return 0; }' 'void r(const int &x) { }\nint main() { volatile int a = 0; r(a); return 0; }' 'void r(int *&p) { p = 0; }\nint main() { int *const a = 0; r(a); return 0; }' 'void r(int &x) { x = 1; }\nint main() { unsigned a = 0; r(a); return 0; }' 'void r(int *&p) { p = 0; }\nint main() { int x[3] = {0}; r(x); return 0; }' 'void r(double &x) { x = 2; }\nint main() { float a = 0; r(a); return 0; }' 'struct S { void m(double &x) { x = 1; } };\nint main() { S s; int a = 0; s.m(a); return 0; }' 'struct S { void m(int & x) { } };\nint main() { S s; const int a = 0; s.m(a); return 0; }' 'struct S { void m(int & x) { } };\nint main() { S s; const volatile int a = 0; s.m(a); return 0; }' 'struct S { void m(const int & x) { } };\nint main() { S s; volatile int a = 0; s.m(a); return 0; }' 'struct S { void m(const int *& x) { } };\nint main() { S s; const int *const a = 0; s.m(a); return 0; }' 'struct S { void m(int (&x)[3]) { } };\nint main() { S s; const int x[3] = {1,2,3}; s.m(x); return 0; }' 'struct S { void m(const int (&x)[3]) { } };\nint main() { S s; volatile int x[3] = {1,2,3}; s.m(x); return 0; }' 'struct S { static void m(int &x) { x = 1; } };\nint main() { const int a = 0; S::m(a); return 0; }' 'struct S { void m(int &x) { x = 1; } void n() { const int a = 0; m(a); } };\nint main() { S s; s.n(); return 0; }' 'struct S { void m(int &x) { x = 1; } };\nint main() { S s; const int a = 0; S *p = &s; p->m(a); return 0; }' 'struct S { void m(int &x) { x = 1; } void m(double &x) { x = 2; } };\nint main() { S s; long a = 0; s.m(a); return 0; }' 'void r(const volatile int &x) { }\nint main() { r(0); return 0; }' 'int g() { return 1; }\nvoid r(const volatile int &x) { }\nint main() { r(g()); return 0; }' 'struct S { void m(const volatile int &x) { } };\nint main() { S s; s.m(0); return 0; }' 'struct S { void m(const int *& x) { } };\nint main() { S s; int *a = 0; s.m(a); return 0; }' 'struct S { void m(int *const *& x) { } };\nint main() { S s; int **a = 0; s.m(a); return 0; }' 'struct S { void m(volatile int & x) { } };\nint main() { S s; long a = 0; s.m(a); return 0; }' 'struct S { void m(const int *& x) { } };\nint main() { S s; char *a = 0; s.m(a); return 0; }'; do n=$((n + 1)); printf '%b\n' "$b" > mlv$n.cpp; echo "mlv$n: $("$ROOT/bin/cicilang++" -c mlv$n.cpp -o mlv$n.o 2>&1 | grep -m1 'error' | sed 's/^[^ ]* //')"; done)" "$(n=0; while [ $n -lt 30 ]; do n=$((n + 1)); echo "mlv$n: $(clang++ -fsyntax-only mlv$n.cpp 2>&1 | grep -m1 'error' | sed 's/^[^ ]* //')"; done)"
# ... AND THE LVALUES THAT BIND ARE RUN AS clang++'s: an overload that drops a qualifier loses to one by value and to the
# const one, a volatile reference, a const array's, a typedef's, a function's, a base's, a const reference's temporary of
# another type, int64_t's and long int's, an enumeration's, a reference's name, an element, a member's own call, and an
# rvalue that `f(int *&)' and `f(const volatile int &)' misfit beside `f(long)', a const volatile reference's lvalues, and a
# pointer's const reference to a pointer of fewer qualifiers
check "C++: the lvalues that bind an lvalue reference, and the overloads that a misfit loses to, run as clang++'s (1.6.51)" "$(printf '%s\n' 'extern "C" int printf(const char *, ...);' '#include <stdint.h>' 'typedef unsigned long u64;' 'int f(int &x) { return 1; }' 'int f(long x) { return 2; }' 'int g(int &x) { return 3; }' 'int g(const int &x) { return 4; }' 'int h(int *&p) { return 5; }' 'int h(long x) { return 6; }' 'int cv(const volatile int &x) { return 16; }' 'int cv(long x) { return 17; }' 'int pc(const int *const &p) { return p == 0 ? 18 : 0; }' 'int pp(const int *const *const &p) { return p == 0 ? 19 : 0; }' 'void vr(volatile int &x) { x = 5; }' 'int sum3(const int (&a)[3]) { return a[0] + a[1] + a[2]; }' 'void su(u64 &x) { x = 7; }' 'void uu(unsigned &x) { x = 8; }' 'int callf(int (&fn)(int)) { return fn(9); }' 'int id(int x) { return x; }' 'struct B { int v; }; struct D : B { };' 'void rb(B &b) { b.v = 10; }' 'int cr(const int &x) { return x + 1; }' 'void r64(int64_t &x) { x = 12; }' 'void rl(long &x) { x = 13; }' 'enum class K { a, b };' 'void rk(K &k) { k = K::b; }' 'struct S { int v = 0; void m(int &x) { x = 14; } void n(int &x) { x = 15; } void h() { m(v); } };' 'int main() { const int c = 0; printf("%d %d %d\n", f(c), g(c), h(0)); int a = 0; printf("%d\n", g(a)); volatile int va = 0; vr(va); printf("%d\n", (int) va);' '  int x[3] = {1, 2, 3}; printf("%d\n", sum3(x)); unsigned long ul = 0; su(ul); unsigned int ui = 0; uu(ui); printf("%lu %u %d\n", ul, ui, callf(id));' '  D d; d.v = 0; rb(d); volatile long vl = 10; printf("%d %d\n", d.v, cr(vl)); long l = 0; r64(l); long int li = 0; rl(li); printf("%ld %ld\n", l, li);' '  K k = K::a; rk(k); S s; s.h(); int &ra = s.v; s.n(ra); S *p = &s; p->m(x[1]); printf("%d %d %d\n", k == K::b, s.v, x[1]);' '  const volatile int &cvr = a; int *ip = 0; int **ipp = 0; printf("%d %d %d %d %d\n", cv(0), cv(cvr), cv(a), pc(ip), pp(ipp)); return 0; }' > mlb.cpp; "$ROOT/bin/cicilang++" mlb.cpp -o mlb 2>&1 | head -1; ./mlb; echo "exit $?")" "$(clang++ -w mlb.cpp -o mlb.ref && ./mlb.ref; echo "exit $?")"
# ... AND A MEMBER OF A CONST OBJECT IS CONST TO THE RULE, A MUTABLE ONE NOT (1.6.51; [expr.ref]/6.2, [dcl.stc]/10;
# cpp_lref_drops_cv/4, cpp_member_own_const_/3): `r(p.v)' over a `const P p', through a pointer to const, a const
# reference, a member of a member and a const member function's own member, free and member, are clang++'s words; each built
check "C++: a member of a const object for a non-const lvalue reference is clang++'s words, free and member (1.6.51)" "$(n=0; for b in 'struct P { int v; };\nvoid r(int &x) { x = 1; }\nint main() { const P p{1}; r(p.v); return 0; }' 'struct P { int v; };\nvoid r(int &x) { x = 1; }\nint main() { P p{1}; const P *q = &p; r(q->v); return 0; }' 'struct S { int v = 0; void g() const { r(v); } static void r(int &x) { x = 1; } };\nint main() { S s; s.g(); return 0; }' 'void r(int &x) { x = 1; }\nstruct S { int v = 0; void g() const { r(v); } };\nint main() { S s; s.g(); return 0; }' 'struct P { int v; };\nvoid r(int &x) { x = 1; }\nint main() { P p{1}; const P &cr = p; r(cr.v); return 0; }' 'struct P { int v; };\nstruct S { void m(int &x) { x = 1; } };\nint main() { S s; const P p{1}; s.m(p.v); return 0; }' 'struct Q { int w; }; struct P { Q q; };\nvoid r(int &x) { x = 1; }\nint main() { const P p{{1}}; r(p.q.w); return 0; }' 'struct P { mutable int v; int w; };\nvoid r(int &x) { x = 5; }\nint main() { const P p{1, 2}; r(p.w); return 0; }'; do n=$((n + 1)); printf '%b\n' "$b" > mco$n.cpp; echo "mco$n: $("$ROOT/bin/cicilang++" -c mco$n.cpp -o mco$n.o 2>&1 | grep -m1 'error' | sed 's/^[^ ]* //')"; done)" "$(n=0; while [ $n -lt 8 ]; do n=$((n + 1)); echo "mco$n: $(clang++ -fsyntax-only mco$n.cpp 2>&1 | grep -m1 'error' | sed 's/^[^ ]* //')"; done)"
# ... AND A MUTABLE MEMBER OF A CONST OBJECT BINDS THE REFERENCE, a const reference takes a const object's member, and the
# overload of a const reference takes it beside a plain one, run as clang++'s: 1.6.51's first form refused this program
check "C++: a mutable member of a const object binds a non-const lvalue reference, and a const member takes the const overload, run as clang++'s (1.6.51)" "$(printf '%s\n' 'extern "C" int printf(const char *, ...);' 'struct P { mutable int v; int w; };' 'struct Q { int w; }; struct R { Q q; mutable Q mq; };' 'void r(int &x) { x = 2; }' 'int c(const int &x) { return x + 1; }' 'int f(int &x) { return 1; }' 'int f(const int &x) { return 2; }' 'struct S { mutable int v = 0; int w = 0; void g() const { r(v); } int h() const { return f(w) * 10 + f(v); } void m(int &x) { x = 4; } };' 'int main() {' '  const P p{1, 2}; r(p.v); P n{1, 2};' '  const R rr{{3}, {4}}; r(rr.mq.w);' '  S s; s.g(); const S cs; S t; t.m(p.v);' '  printf("%d %d %d %d %d %d\n", p.v, c(p.w), f(p.w), f(n.w), rr.mq.w, f(rr.q.w));' '  printf("%d %d %d\n", s.v, cs.h(), f(p.v));' '  return 0;' '}' > cm.cpp; "$ROOT/bin/cicilang++" cm.cpp -o cm 2>&1 | head -1; ./cm; echo "exit $?")" "$(clang++ -w cm.cpp -o cm.ref && ./cm.ref; echo "exit $?")"
# C++: OF THE PROGRAM'S OWN OVERLOADS THAT TAKE THE ARGUMENTS EXACTLY, THE BEST BY [over.ics.rank]/3.2, OR NONE (1.6.52;
# cpp_exact_ranked/4, cpp_member_exact_ranked/6, cpp_exact_better/3, cpp_ptr_top_same/2): a by-value parameter beside a
# reference, `volatile int &' beside `const int &', two parameters that each favour another overload, prototypes, a
# pointer's `int *const &', an argument's namespace, a qualified call, a member, a static member and a member's own call are
# clang++'s `call to 'f' is ambiguous' (`call to member function 'm' is ambiguous'); each took the first declared
check "C++: two of the program's own overloads that take the arguments exactly and that no binding tells apart are an ambiguous call, free and member (1.6.52)" "$(n=0; for b in 'int f(int x) { return 1; }\nint f(int &x) { return 2; }\nint main() { int a = 0; return f(a); }' 'int f(int x) { return 1; }\nint f(const int &x) { return 2; }\nint main() { int a = 0; return f(a); }' 'int f(int x) { return 1; }\nint f(const int &x) { return 2; }\nint main() { return f(0); }' 'int f(int &&x) { return 1; }\nint f(int x) { return 2; }\nint main() { return f(0); }' 'int f(volatile int &x) { return 2; }\nint f(const int &x) { return 1; }\nint main() { int a = 0; return f(a); }' 'struct S { int v; };\nint f(S x) { return 1; }\nint f(const S &x) { return 2; }\nint main() { S s{0}; return f(s); }' 'int f(int x, int &y) { return 1; }\nint f(int &x, int y) { return 2; }\nint main() { int a = 0, b = 0; return f(a, b); }' 'int f(const int &x, int &y) { return 1; }\nint f(int &x, const int &y) { return 2; }\nint main() { int a = 0, b = 0; return f(a, b); }' 'int f(int x);\nint f(int &x);\nint main() { int a = 0; return f(a); }\nint f(int x) { return 1; }\nint f(int &x) { return 2; }' 'int f(int *p) { return 1; }\nint f(int *const &p) { return 2; }\nint main() { int *p = 0; return f(p); }' 'namespace N { struct T { }; int g(T x) { return 1; } int g(const T &x) { return 2; } }\nint main() { N::T t; return g(t); }' 'int f(int x, int y) { return 1; }\nint f(int &x, const int &y) { return 2; }\nint main() { int a = 0; return f(a, 1); }' 'namespace N { int f(int x) { return 1; } int f(int &x) { return 2; } }\nint main() { int a = 0; return N::f(a); }' 'struct S { int m(int x) { return 1; } int m(int &x) { return 2; } };\nint main() { S s; int a = 0; return s.m(a); }' 'struct S { static int m(int x) { return 1; } static int m(int &x) { return 2; } };\nint main() { int a = 0; return S::m(a); }' 'struct S { int m(int x) { return 1; } int m(int &x) { return 2; } void n() { int a = 0; m(a); } };\nint main() { S s; s.n(); return 0; }'; do n=$((n + 1)); printf '%b\n' "$b" > amb$n.cpp; echo "amb$n: $("$ROOT/bin/cicilang++" -c amb$n.cpp -o amb$n.o 2>&1 | grep -m1 'error' | sed 's/^[^ ]* //')"; done)" "$(n=0; while [ $n -lt 16 ]; do n=$((n + 1)); echo "amb$n: $(clang++ -fsyntax-only amb$n.cpp 2>&1 | grep -m1 'error' | sed 's/^[^ ]* //')"; done)"
# ... AND THE BEST IS TAKEN, run as clang++'s: the less qualified reference of one type ([over.ics.rank]/3.2.6), declared
# after the other or before, an rvalue reference for an rvalue beside an lvalue one (/3.2.3), two parameters of which one
# tells them apart, a prototype and its definition as one function, a pointer's reference, a value beside a reference
# for an rvalue, a conversion beside an exact one, a pointer beside a reference to another pointer type, and a member's, its
# const overload by the object's qualifier
check "C++: of the program's own overloads that take the arguments exactly, the best by the reference bindings is taken, free and member, run as clang++'s (1.6.52)" "$(printf '%s\n' 'extern "C" int printf(const char *, ...);' 'int f1(const int &x) { return 2; }' 'int f1(int &x) { return 1; }' 'int f2(const volatile int &x) { return 2; }' 'int f2(const int &x) { return 1; }' 'int f3(int &&x) { return 1; }' 'int f3(const int &x) { return 2; }' 'int f4(int &&x) { return 1; }' 'int f4(int &x) { return 2; }' 'int f5(int &x, int &y) { return 1; }' 'int f5(const int &x, int &y) { return 2; }' 'int f6(int x);' 'int f6(int x) { return 1; }' 'int f7(const int *const &p) { return 1; }' 'int f7(const int *&p) { return 2; }' 'int f8(int x) { return 1; }' 'int f8(int &x) { return 2; }' 'int f9(char x) { return 1; }' 'int f9(int &x) { return 2; }' 'int f10(int &x, int y) { return 1; }' 'int f10(const int &x, int y) { return 2; }' 'int f11(int *const &p) { return 2; }' 'int f12(int *p) { return 1; }' 'int f12(long *const &p) { return 2; }' 'struct S { int m(const int &x) { return 2; } int m(int &x) { return 1; } int n(int x) const { return 1; } int n(int &x) { return 2; } int k(int &x) { return 1; } int k(int &x) const { return 2; } };' 'int main() {' '  int a = 0; const int c = 0; const int *cp = 0; int *ip = 0;' '  printf("%d %d %d %d %d\n", f1(a), f1(c), f2(a), f3(0), f3(a));' '  printf("%d %d %d %d %d\n", f4(a), f4(0), f5(a, a), f6(a), f7(cp));' '  printf("%d %d %d %d %d\n", f8(0), f9(a), f10(a, 1), f11(ip), f12(ip));' '  S s; const S &cs = s;' '  printf("%d %d %d %d %d\n", s.m(a), s.m(c), s.n(a), s.k(a), cs.k(a));' '  return 0;' '}' > rk.cpp; "$ROOT/bin/cicilang++" rk.cpp -o rk 2>&1 | head -1; ./rk; echo "exit $?")" "$(clang++ -w rk.cpp -o rk.ref && ./rk.ref; echo "exit $?")"
# C++: A CANDIDATE THAT AN ARGUMENT MISFITS IS NO CANDIDATE (1.6.53; [over.match.viable]/3; cpp_viable_cands/3 in
# cpp_fn_best/4, cpp_viable_mcands/6 in cpp_method/5): beside an ellipsis a reference of another type, a const object for
# a non-const reference, an rvalue for one and an integer for a pointer take the ellipsis, free, member and static, and
# beside a conversion the conversion, run as clang++'s; each took the misfitting one, and 1.6.51's rule refused a member's
check "C++: a candidate that an argument misfits is no candidate beside an ellipsis or a conversion, free and member, run as clang++'s (1.6.53)" "$(printf '%s\n' 'extern "C" int printf(const char *, ...);' 'struct E { };' 'int f1(double &x) { return 1; }' 'int f1(...) { return 2; }' 'int f2(int &x) { return 1; }' 'int f2(...) { return 2; }' 'int f3(int *p) { return 1; }' 'int f3(...) { return 2; }' 'int f4(int &x) { return 1; }' 'int f4(long x) { return 2; }' 'int f4(...) { return 3; }' 'int f5(int x) { return 1; }' 'int f5(...) { return 2; }' 'struct S { int m(double &x) { return 1; } int m(...) { return 2; } static int s(int *p) { return 1; } static int s(...) { return 2; } int k(double &x) { return 1; } int k(long x) { return 2; } };' 'int main() {' '  int a = 0; const int c = 0; E e; S o;' '  printf("%d %d %d %d %d\n", f1(a), f2(c), f2(0), f3(5), f4(0));' '  printf("%d %d %d %d %d %d\n", f5(2.5), f5(e), o.m(a), S::s(7), o.k(a), f2(a));' '  return 0;' '}' > el.cpp; "$ROOT/bin/cicilang++" el.cpp -o el 2>&1 | head -1; ./el; echo "exit $?")" "$(clang++ -w el.cpp -o el.ref && ./el.ref; echo "exit $?")"
# ... AND WHERE NO OTHER CANDIDATE TAKES THE CALL, an ellipsis member of more named parameters among them, the misfit is
# refused in clang++'s words still
check "C++: a call that every candidate misfits is refused in clang++'s words still, free and member (1.6.53)" "$(n=0; for b in 'int f(double *p) { return 1; }\nint f(long x) { return 2; }\nint main() { int a = 0; return f(&a); }' 'struct S { int m(double &x) { return 1; } };\nint main() { S s; int a = 0; return s.m(a); }' 'struct S { int m(double &x) { return 1; } int m(double &x, int y) { return 2; } };\nint main() { S s; int a = 0; return s.m(a); }' 'struct S { int m(double &x) { return 1; } int m(int a, int b, ...) { return 2; } };\nint main() { S s; int a = 0; return s.m(a); }'; do n=$((n + 1)); printf '%b\n' "$b" > elr$n.cpp; echo "elr$n: $("$ROOT/bin/cicilang++" -c elr$n.cpp -o elr$n.o 2>&1 | grep -m1 'error' | sed 's/^[^ ]* //')"; done)" "$(n=0; while [ $n -lt 4 ]; do n=$((n + 1)); echo "elr$n: $(clang++ -fsyntax-only elr$n.cpp 2>&1 | grep -m1 'error' | sed 's/^[^ ]* //')"; done)"
if [ "$failures" -eq 0 ]; then echo "GREEN: driver"; else echo "RED: $failures failure(s)"; exit 1; fi
