#include <cstdio>
static int live = 0, lim = 99, made = 0;
struct T { int id; T(int i) : id(i) { if (++made == lim) throw i; live++; } T() : T(7) {} T(const T &o) : id(o.id) { if (++made == lim) throw id; live++; } ~T() { live--; } }; struct Ag { T a; T b[2]; T c; }; T mk(int i) { return T(i); }
template <class F> void run(const char *n, F f) { int bad = 0, tot = 0; for (lim = 1; lim < 16; lim++) { made = 0; live = 0; try { f(); } catch (int) { tot++; } if (live) bad++; } printf("%s bad %d thrown %d\n", n, bad, tot); }
int main() {
  run("2x2", [] { T a[2][2] = {{T(1), T(2)}, {T(3), T(4)}}; }); run("2x2 short", [] { T a[2][3] = {{T(1)}, {mk(3), T(4)}}; }); run("default", [] { T a[2][2][2]; }); run("empty", [] { T a[2][2] = {}; }); run("copy", [] { T x(1); T a[2][2] = {{x, x}, {x, x}}; });
  run("record", [] { Ag a[2] = {{T(1), {T(2), T(3)}, T(4)}, {1, {2, 3}, 4}}; }); run("rec 2x2", [] { Ag a[2][2] = {{{T(1), {T(2), T(3)}, T(4)}, {1, {2, 3}, 4}}}; }); run("new", [] { T *p = new T[3]{1, 2, 3}; delete[] p; }); run("newrec", [] { Ag *p = new Ag[2]{{1, {2, 3}, 4}}; delete[] p; });
  run("elided", [] { T a[2][2] = {1, 2, 3, 4}; }); run("member", [] { struct M { T a[2][2]; T b; } m{{{1, 2}, {3, 4}}, 5}; }); run("ctor", [] { struct M { T a[2][2]; T b; M() : a{{1, 2}, {3, 4}}, b(6) {} } m; }); run("ctor2", [] { struct M { T a[2][2]; T b; } m; M n = m; });
  run("lambda", [] { T a[2][2]; auto f = [a] { return a[1][1].id; }; f(); }); return 0; }
