#!/bin/sh
# grow.sh -- THE COMPILE TIME GROWS AS THE FILE, NOT AS ITS SQUARE (1.6.196). Each form is a file that awk writes, at N and at 4N
# lines or names; both are built, and the processor time of the builds is compared, the start-up taken off -- the children's user and
# system time by the shell's `times', never the wall clock, so another load on the box adds little. A form of linear time gives a
# ratio near 4 and one of quadratic time one near 16; the bound stands between them at 8.
#
#   sh grow.sh ROOT [NAME ...]     ROOT's bin/cicilang and bin/cicilang++, each form or those named: a line a form, `ok' or `BAD';
#                                  the exit status 1 where one is BAD
# or from a gate, a file of functions: . grow.sh; GROW_ROOT=$ROOT GROW_DIR=$D grow_said NAME ... prints `NAME ok' or `NAME BAD x12.3'

GROW_BOUND=${GROW_BOUND:-8}
# a form's line: NAME, the mode, N, the file's extension
grow_forms() { cat <<'EOT'
enum     s  900  c
enums    s  500  c
strings  c  300  c
globals  c  300  c
funcs    c   60  c
structs  s  300  c
body     c  150  c
names    s 1500  c
labels   c  120  c
desig    c  400  c
defines  s 1500  c
conds    s 1500  c
macros   s  100  c
header   s 1500  c
xclass   s  100  cpp
xover    s   16  cpp
xenum    s  900  cpp
xconst   s  200  cpp
EOT
}
# the text of a form at N
grow_text() { awk -v f="$1" -v n="$2" 'BEGIN {
  m = "int main(void) { return 0; }"; if (f ~ /^x/) m = "int main() { return 0; }"
  if (f == "enum" || f == "xenum") { print "enum big {"; for (i = 0; i < n; i++) print "  name_" i " = " i * 3 ","; print "};\n" m }
  if (f == "enums") { for (i = 0; i < n; i++) print "enum E" i " { A" i ", B" i ", C" i " };"; print m }
  if (f == "strings") { print "int puts(const char *);\nint main(void) {"; for (i = 0; i < n; i++) print "  puts(\"s" i "\");"; print "  return 0; }" }
  if (f == "globals") { for (i = 0; i < n; i++) print "int v" i " = " i ";\nconst char *p" i " = \"text " i "\";"; print m }
  if (f == "funcs") { for (i = 0; i < n; i++) print "static int f" i "(int a, int b) { int c = a * " i " + b; if (c > 10) c -= b; return c; }\nint g" i "(int x) { return f" i "(x, " i "); }"; print m }
  if (f == "structs") { for (i = 0; i < n; i++) print "struct s" i " { int a; char *b; double c; };\nstruct s" i " v" i ";"; print m }
  if (f == "body") { print "int main(void) { int s = 0; int i;"; for (i = 0; i < n; i++) print "  for (i = 0; i < " i "; i++) { s += i; if (s > 100) break; }"; print "  return s & 1; }" }
  if (f == "names") { print "int main(void) {"; for (i = 0; i < n; i++) print "  int x" i ";"; print "  return 0; }" }
  if (f == "desig") { print "int a[" n "] = {"; for (i = 0; i < n; i++) print "  [" i "] = " i ","; print "};\n" m }
  if (f == "conds") { for (i = 0; i < n; i++) print "#ifdef X" i "\nint x" i ";\n#endif"; print "#define ONE const\nONE int one = 1;\n" m }
  if (f == "labels") { print "int main(void) { int a = 0;"; for (i = 0; i < n; i++) print "L" i ": a += 1; if (a == -" i + 1 ") goto L" (i * 7) % n ";"; print "  return a & 1; }" }
  if (f == "defines") { for (i = 0; i < n; i++) print "#define M" i " " i; print m }
  if (f == "macros") { for (i = 0; i < 12; i++) print "#define A" i "(x) ((x) + K" i ")\n#define K" i " " i; for (i = 0; i < n; i++) print "static int f" i "(int a) { return A" i % 12 "(a) + " i "; }\nint g" i "(void) { return f" i "(1); }"; print m }
  if (f == "header") { print "#include \"header_" n ".h\"\nint main(void) { return data[0]; }" }
  if (f == "header.h") { print "static const char data[] ="; for (i = 0; i < n; i++) printf "\"TWFuIGlzIGRpc3Rpbmd1aXNoZWQsIG5vdCBvbmx5IGJ5IGhpcyByZWFzb24%06d\"\n", i; print ";" }
  if (f == "xclass") { print "class C { int a = 0; public:"; for (i = 0; i < n; i++) print "  int m" i "(int x) { a += x; return a; }"; print "};\nint main() { C c; int s = 0;"; for (i = 0; i < n; i++) print "  s += c.m" i "(1);"; print "  return s & 1; }" }
  if (f == "xover") { for (i = 0; i < n; i++) print "struct T" i " { int v; };\nint f(T" i " t) { return t.v + " i "; }"; print "int main() { int s = 0;"; for (i = 0; i < n; i++) print "  { T" i " t{1}; s += f(t); }"; print "  return s & 1; }" }
  if (f == "xconst") { for (i = 0; i < n; i++) print "constexpr int k" i " = " i ";"; print "int main() { int s = 0;"; for (i = 0; i < n; i++) print "  s += k" i ";"; print "  return s & 1; }" }
}'; }
# the processor time of a build in hundredths of a second: the children's line of `times', `0m1.23s 0m0.04s'
grow_cpu() { ( cd "$GROW_DIR" || exit; case $1 in c) set -- -c -o /dev/null "$2" ;; *) set -- -fsyntax-only "$2" ;; esac
    for _gr_f; do :; done; case $_gr_f in *.cpp) "$GROW_ROOT/bin/cicilang++" "$@" ;; *) "$GROW_ROOT/bin/cicilang" --no-kb "$@" ;; esac > "$_gr_f.said" 2>&1 < /dev/null || echo "exit $?" >> "$_gr_f.said"; times ) |
  awk 'NR == 2 { t = 0; for (i = 1; i <= 2; i++) { split($i, a, "m"); sub("s", "", a[2]); t += a[1] * 60 + a[2] } printf "%d\n", t * 100 }'; }
# a form's file at N
grow_file() { grow_text "$1" "$2" > "$GROW_DIR/$1_$2.$3"; case $1 in header) grow_text header.h "$2" > "$GROW_DIR/$1_$2.h" ;; esac; }
# grow_said NAME ...: each form's line -- its times at N and at 4N, the start-up's taken off, and their ratio. A build that says a
# word is BAD by itself. The smaller file is built before and after the larger one, and its time is the mean of the two
grow_said() { : "${GROW_ROOT:?}" "${GROW_DIR:?}"; mkdir -p "$GROW_DIR"; echo 'int main(void) { return 0; }' > "$GROW_DIR/nil.c"; echo 'int main() { return 0; }' > "$GROW_DIR/nil.cpp"
  [ $# -gt 0 ] || set -- $(grow_forms | awk '{ print $1 }')
  _gr_c=; _gr_x=
  for _gr_n; do
    set -- $(grow_forms | awk -v n="$_gr_n" '$1 == n'); [ $# = 4 ] || { echo "$_gr_n BAD: no such form"; continue; }
    _gr_4=$(($3 * 4)); grow_file "$1" "$3" "$4"; grow_file "$1" "$_gr_4" "$4"
    case $4 in cpp) [ -n "$_gr_x" ] || _gr_x=$(grow_cpu s nil.cpp); _gr_0=$_gr_x ;; *) [ -n "$_gr_c" ] || _gr_c=$(grow_cpu s nil.c); _gr_0=$_gr_c ;; esac
    _gr_a=$(grow_cpu "$2" "$1_$3.$4"); _gr_b=$(grow_cpu "$2" "$1_$_gr_4.$4"); _gr_d=$(grow_cpu "$2" "$1_$3.$4")
    awk -v f="$1" -v n="$3" -v z="$_gr_0" -v a="$_gr_a" -v b="$_gr_b" -v d="$_gr_d" -v m="$GROW_BOUND" -v w="$(cat "$GROW_DIR/$1_$3.$4.said" "$GROW_DIR/$1_$_gr_4.$4.said" | head -1)" 'BEGIN {
      s = (a + d) / 2 - z; if (s < 4) s = 4; b -= z; r = b / s; printf "%s %s", f, (w != "" ? "BAD: " w : r > m ? "BAD" : "ok"); if (ENVIRON["GROW_BARE"] == "" || r > m) printf " x%.1f (%d: %.2f s, %d: %.2f s)", r, n, s / 100, 4 * n, b / 100; printf "\n" }'
  done; }
case ${0##*/} in grow.sh)
  [ $# -gt 0 ] || { echo "sh grow.sh ROOT [NAME ...]" >&2; exit 2; }
  GROW_ROOT=$(cd "$1" && pwd) || exit 2; shift; GROW_DIR=$(mktemp -d "${TMPDIR:-/tmp}/cicilang-grow-XXXXXX") || exit 2; trap 'rm -rf "$GROW_DIR"' EXIT
  grow_said "$@" > "$GROW_DIR/said"; cat "$GROW_DIR/said"; ! grep -q ' BAD' "$GROW_DIR/said" ;;
esac
