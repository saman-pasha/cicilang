// a reference to a pointer bound to an array: the temporary pointer that the array decays to ([dcl.init.ref]/5; 1.6.214)
extern "C" int printf(const char *, ...);
int f(int *const &p) { return p[1]; }
int g(int *&&p) { p++; return *p; }
int h(const int *const &p) { return p[2]; }
struct S { int *const &r; S(int *const &q) : r(q) {} };
int two(); int main() { printf("%d\n", two()); int a[3] = {1, 2, 3}; int *const &p = a; printf("%d\n", *p); printf("%d %d %d\n", f(a), g(a), h(a)); int *&&q = a; q++; printf("%d\n", *q); const int *const &s = a; printf("%d\n", s[2]);
  const char *const &t = "abc"; printf("%s\n", t); int (*const &fr)(int *const &) = f; printf("%d\n", fr(a)); void *const &v = a; printf("%d\n", v == a); }
struct R { const int *const &r; R(const int *const &q) : r(q) {} };
template <class T> T first(const T *const &p) { return *p; } int row(int (*const &p)[2]) { return p[1][1]; } static int ga[2] = {8, 9}; int *const &gr = ga; const int *const &gs = ga;
int two() { int m[2][2] = {{1, 2}, {3, 4}}; int b[2] = {5, 6}; int (&rb)[2] = b; int *const &p = rb; static int *const &sp = ga; auto l = [&] { int *const &q = b; return q[1]; }; return row(m) * 1000 + first<int>(b) * 100 + p[1] * 10 + l() + sp[1] + gr[0] + gs[1]; }
