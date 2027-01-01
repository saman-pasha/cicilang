#!/bin/sh
# grow.sh -- THE COMPILE TIME GROWS AS THE FILE, NOT AS ITS SQUARE (1.6.196). Each form is a file that awk writes, at N and at 4N
# lines or names; both are built, each under a cap of its processor time and of its memory (1.6.218), and the processor time of the builds is compared, the start-up taken off -- the children's user and
# system time by the shell's `times', never the wall clock. A form of linear time gives a ratio near 4 and one of quadratic time one
# near 16; the bound is 6.5, which a quadratic part passes once it is as large as the linear one at 4N.
#
#   sh test/grow.sh                the gate (1.6.218): each form over this checkout, GREEN or RED
#   sh test/grow.sh ROOT [NAME ...]    ROOT's bin/cicilang and bin/cicilang++, each form or those named: a line a form, `ok' or
#                                  `BAD', said as it comes, $GROW_JOBS forms at a time (3); the exit status 1 where one is BAD
# or from a gate, a file of functions: . grow.sh; GROW_ROOT=$ROOT GROW_DIR=$D GROW_BARE=1 grow_said NAME ... prints `NAME ok' or
# `NAME BAD x12.3 (...)'

GROW_BOUND=${GROW_BOUND:-6.5}
# a form's line: NAME, the mode (s -fsyntax-only, c -c), N, the file's extension
grow_forms() { cat <<'EOT'
enum     s 1200  c
enums    s  500  c
strings  c  300  c
globals  c  300  c
funcs    c   60  c
structs  s  300  c
body     c  150  c
names    s 1500  c
labels   c  120  c
desig    c  800  c
defines  s 1500  c
defuse   s  150  c
conds    s 1500  c
web      s   60  c
logic    s  180  c
tern     s   25  c
header   s 1500  c
xclass   s  100  cpp
xchain   c    4  cpp
xobjs    c   40  cpp
xunits   s  500  cpp
xover    s   16  cpp
xconst   s  600  cpp
switch   s 1200  c
xenum    s 1000  cpp
condfn   s  150  c
blktag   s  150  c
ptrs     s  100  c
attrs    s  400  c
xattrs   s  400  cpp
sizeofs  s  400  c
partlines s 1500 c
EOT
}
# the text of a form at N
grow_text() { awk -v f="$1" -v n="$2" 'BEGIN {
  m = "int main(void) { return 0; }"; if (f ~ /^x/) m = "int main() { return 0; }"
  if (f == "enum") { print "enum big {"; for (i = 0; i < n; i++) print "  name_" i " = " i * 3 ","; print "};\n" m }
  if (f == "enums") { for (i = 0; i < n; i++) print "enum E" i " { A" i ", B" i ", C" i " };"; print m }
  if (f == "strings") { print "int puts(const char *);\nint main(void) {"; for (i = 0; i < n; i++) print "  puts(\"s" i "\");"; print "  return 0; }" }
  if (f == "globals") { for (i = 0; i < n; i++) print "int v" i " = " i ";\nconst char *p" i " = \"text " i "\";"; print m }
  if (f == "funcs") { for (i = 0; i < n; i++) print "static int f" i "(int a, int b) { int c = a * " i " + b; if (c > 10) c -= b; return c; }\nint g" i "(int x) { return f" i "(x, " i "); }"; print m }
  if (f == "structs") { for (i = 0; i < n; i++) print "struct s" i " { int a; char *b; double c; };\nstruct s" i " v" i ";"; print m }
  if (f == "body") { print "int main(void) { int s = 0; int i;"; for (i = 0; i < n; i++) print "  for (i = 0; i < " i "; i++) { s += i; if (s > 100) break; }"; print "  return s & 1; }" }
  if (f == "partlines") { print "int g(int, int);\nint main(void) { int k = 0; int t[] = {"; for (i = 0; i < n; i++) print "  g(k, " i "),"; print "  }; return t[0]; }" }
  if (f == "names") { print "int main(void) {"; for (i = 0; i < n; i++) print "  int x" i ";"; print "  return 0; }" }
  if (f == "desig") { print "int a[" n "] = {"; for (i = 0; i < n; i++) print "  [" i "] = " i ","; print "};\n" m }
  if (f == "conds") { for (i = 0; i < n; i++) print "#ifdef X" i "\nint x" i ";\n#endif"; print "#define ONE const\nONE int one = 1;\n" m }
  if (f == "labels") { print "int main(void) { int a = 0;"; for (i = 0; i < n; i++) print "L" i ": a += 1; if (a == -" i + 1 ") goto L" (i * 7) % n ";"; print "  return a & 1; }" }
  if (f == "defines") { for (i = 0; i < n; i++) print "#define M" i " " i; print m }
  if (f == "defuse") { for (i = 0; i < n; i++) print "#define M" i " " i; print "#define ONE const\nONE int one = 1;\nint main(void) { int x = 0;"; for (i = 0; i < n; i++) print "  x += M" i ";"; print "  return x & 1; }" }
  if (f == "web") { print "#define STR(x) #x"; for (k = 0; k < 3; k++) { printf "#define W%d", k; for (i = 0; i < n; i++) printf " W%d", k + 1; print "" } print "#define W3 1\nconst char *s = STR(W0);\n" m }
  if (f == "logic") { print "int f(int a) { return"; for (i = 0; i < n; i++) print "  a != " i " &&"; print "  1; }\n" m }
  if (f == "tern") { print "int f(int a) { return"; for (i = 0; i < n; i++) print "  a == " i " ? " i * 2 " :"; print "  0; }\n" m }
  if (f == "header") { print "#include \"header_" n ".h\"\nint main(void) { return data[0]; }" }
  if (f == "header.h") { print "static const char data[] ="; for (i = 0; i < n; i++) printf "\"TWFuIGlzIGRpc3Rpbmd1aXNoZWQsIG5vdCBvbmx5IGJ5IGhpcyByZWFzb24%06d\"\n", i; print ";" }
  if (f == "xchain") { print "struct P { int n; P(int n = 0) noexcept : n(n) {} P(const char *) noexcept : n(1) {} P(const P &o) noexcept : n(o.n) {} ~P() {} friend P operator/(const P &a, const P &b) noexcept { return P(a.n + b.n); } };"; print "struct O { int k; explicit O(const P &p) noexcept : k(p.n) {} O(const O &) = delete; O(O &&o) noexcept : k(o.k) {} O &operator<<(int v) { k += v; return *this; } };"; print "template <class T> T &&operator<<(T &&o, const char *) noexcept { return static_cast<T &&>(o); }"; printf "int f(P r) { O(r"; for (i = 0; i < n; i++) printf " / \"a%d\"\n", i; print ") << \"h\"; return 0; }\n" m }
  if (f == "xobjs") { print "struct A { int v; A(int); ~A(); };\nvoid use(int);\nvoid f() {"; for (i = 0; i < n; i++) print "  A a" i "(" i "); use(" i ");"; print "}\n" m }
  if (f == "xclass") { print "class C { int a = 0; public:"; for (i = 0; i < n; i++) print "  int m" i "(int x) { a += x; return a; }"; print "};\nint main() { C c; int s = 0;"; for (i = 0; i < n; i++) print "  s += c.m" i "(1);"; print "  return s & 1; }" }
  if (f == "xunits") { print "struct S { int a; };"; for (i = 0; i < n; i++) print "int v" i ";"; print m }
  if (f == "xover") { for (i = 0; i < n; i++) print "struct T" i " { int v; };\nint f(T" i " t) { return t.v + " i "; }"; print "int main() { int s = 0;"; for (i = 0; i < n; i++) print "  { T" i " t{1}; s += f(t); }"; print "  return s & 1; }" }
  if (f == "switch" || f == "xenum") { print "enum big {"; for (i = 0; i < n; i++) print "  name_" i ","; print "};\nenum big obj = name_1;" }
  if (f == "switch") { print "int f(enum big e) {\n  switch (e) {"; for (i = 0; i < n; i++) print "  case name_" i ":"; print "    return 1;\n  }\n  return 0;\n}\n" m }
  if (f == "ptrs") { print "int g[10];\nint main(void) { int s = 0;"; for (i = 0; i < n; i++) print "  int *q" i " = &g[" i % 10 "]; s += *q" i ";"; print "  return s & 1; }" }
  if (f == "attrs" || f == "xattrs") { for (i = 0; i < n; i++) print "static inline __attribute__((always_inline)) int f" i "(int a) { return a + " i "; }\nint v" i " __attribute__((aligned(8), unused));"; print m }
  if (f == "sizeofs") { print "int v0;"; for (i = 1; i < n; i++) print "int v" i " = sizeof(v" i - 1 " + 1);"; print m }
  if (f == "condfn") { for (i = 0; i < n; i++) print "int f" i "(int a, int b) { int c = a == " i " ? b : a; return a > b ? c : " i "; }"; print m }
  if (f == "blktag") { for (i = 0; i < n; i++) print "struct s" i " { int a; };\nint g" i "(struct s" i " *p) { { struct s" i " v = *p; if (v.a) return 1; } return p->a; }"; print m }
  if (f == "xenum") { print "int f(enum big e) { return e == name_2 || e == obj; }\n" m }
  if (f == "xconst") { for (i = 0; i < n; i++) print "constexpr int k" i " = " i ";"; print "int main() { int s = 0;"; for (i = 0; i < n; i++) print "  s += k" i ";"; print "  return s & 1; }" }
}'; }
# the processor time of a command's processes in thousandths of a second: the children's line of `times', `0m1.23s 0m0.04s'
grow_took() { awk 'NR == 2 { t = 0; for (i = 1; i <= 2; i++) { split($i, a, "m"); sub("s", "", a[2]); t += a[1] * 60 + a[2] } printf "%d", t * 1000 }'; }
grow_run() { cd "$GROW_DIR" || exit; CICILANG_NO_IR_CACHE=1; export CICILANG_NO_IR_CACHE; ulimit -v 2867200 2>/dev/null; ulimit -t "${GROW_CAP:-120}" 2>/dev/null; _gr_f=$2; case $1 in c) set -- -c -o /dev/null "$2" ;; *) set -- -fsyntax-only "$2" ;; esac
  case $_gr_f in *.cpp) "$GROW_ROOT/bin/cicilang++" "$@" ;; *) "$GROW_ROOT/bin/cicilang" --no-kb "$@" ;; esac > "$_gr_f.said" 2>&1 < /dev/null || echo "exit $?" >> "$_gr_f.said"; }
grow_cpu() { ( grow_run "$1" "$2"; times ) | grow_took; }
# a form's file at N
grow_file() { grow_text "$1" "$2" > "$GROW_DIR/$1_$2.$3"; case $1 in header) grow_text header.h "$2" > "$GROW_DIR/$1_$2.h" ;; esac; }
# grow_said NAME ...: each form's line -- its times at N and at 4N, the start-up's taken off, and their ratio. A build that says a word
# is BAD by itself. A ratio past the bound is measured again, three times at most, and the least one stands: a load that comes and
# goes makes one measure of a linear text long, and no measure of a quadratic one short
grow_said() { : "${GROW_ROOT:?}" "${GROW_DIR:?}"; mkdir -p "$GROW_DIR"; echo 'int main(void) { return 0; }' > "$GROW_DIR/nil.c"; echo 'int main() { return 0; }' > "$GROW_DIR/nil.cpp"
  [ $# -gt 0 ] || set -- $(grow_forms | awk '{ print $1 }')
  for _gr_n; do
    set -- $(grow_forms | awk -v n="$_gr_n" '$1 == n'); [ $# = 4 ] || { echo "$_gr_n BAD: no such form"; continue; }
    _gr_4=$(($3 * 4)); grow_file "$1" "$3" "$4"; grow_file "$1" "$_gr_4" "$4"; _gr_r=; _gr_i=0
    while [ $_gr_i -lt 3 ]; do
      _gr_i=$((_gr_i + 1)); _gr_0=$(grow_cpu s "nil.$4"); _gr_a=$(grow_cpu "$2" "$1_$3.$4"); _gr_b=$(grow_cpu "$2" "$1_$_gr_4.$4")
      _gr_r=$(awk -v z="$_gr_0" -v a="$_gr_a" -v b="$_gr_b" -v n="$3" -v o="$_gr_r" 'BEGIN { s = a - z; if (s < 40) s = 40; b -= z; if (b < 0) b = 0; r = b / s; split(o, p, " "); if (o != "" && p[1] < r) print o; else printf "%.1f (%d: %.2f s, %d: %.2f s)\n", r, n, s / 1000, 4 * n, b / 1000 }')
      _gr_w=$(cat "$GROW_DIR/$1_$3.$4.said" "$GROW_DIR/$1_$_gr_4.$4.said" | head -1); [ -z "$_gr_w" ] || break
      awk -v r="${_gr_r%% *}" -v m="$GROW_BOUND" 'BEGIN { exit !(r > m) }' || break
    done
    if [ -n "$_gr_w" ]; then echo "$1 BAD: $_gr_w"; elif awk -v r="${_gr_r%% *}" -v m="$GROW_BOUND" 'BEGIN { exit !(r > m) }'; then echo "$1 BAD x$_gr_r"; elif [ -n "${GROW_BARE:-}" ]; then echo "$1 ok"; else echo "$1 ok x$_gr_r"; fi
  done; }
case ${0##*/} in grow.sh)
  if [ $# -eq 0 ]; then
    HERE=$(cd "$(dirname "$0")" && pwd); . "$HERE/config.sh"
    [ -x "$C" ] || { echo "SKIP (no cocolog binary at $C -- set COCOLOG)"; exit 0; }
    [ -f "$ROOT/library/cicilang.so" ] || { echo "SKIP (no library/cicilang.so -- sh module/build.sh)"; exit 0; }
    if sh "$HERE/grow.sh" "$ROOT"; then echo "GREEN: growth"; exit 0; else echo "RED: a form's time grows as its square"; exit 1; fi
  fi
  if [ "$1" = --one ]; then GROW_ROOT=$2; GROW_DIR=$3/$4; mkdir -p "$GROW_DIR"; grow_said "$4"; exit; fi
  GROW_ROOT=$(cd "$1" && pwd) || exit 2; shift; GROW_DIR=$(mktemp -d "${TMPDIR:-/tmp}/cicilang-grow-XXXXXX") || exit 2; trap 'rm -rf "$GROW_DIR"' EXIT
  [ $# -gt 0 ] || set -- $(grow_forms | awk '{ print $1 }')
  printf '%s\n' "$@" | xargs -n 1 -P "${GROW_JOBS:-3}" sh "$0" --one "$GROW_ROOT" "$GROW_DIR" 2>&1 | tee "$GROW_DIR/said"; [ "$(grep -c ' ok' "$GROW_DIR/said")" -eq $# ] ;;
esac
