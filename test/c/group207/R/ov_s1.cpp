#include <cstdio>
struct B {}; struct D : B {}; struct S : B { S(int); S(const S &); }; struct C1 { C1(int); }; template <class T> struct Vt { Vt(T); };
template <class T> int a(T &, ...) { return 1; } template <class U> int a(const int &, U (&)[3]) { return 3; }
int b(const S &) { return 1; } int b(S &&) { return 2; }
S::S(int) {} S::S(const S &) {}
int fn(int x) { return x; }
template <class U> int c(B, U) { return 2; } template <class T> int c(const int &, T (*)(T)) { return 3; }
int main() { const int ci = 1; int ar[3]; int run(); printf("%d %d %d %d\n", a(ci, ar), b(ci), c({}, fn), run()); }
struct Q : B { int w; Q(const B &) : w(1) {} Q(int) : w(2) {} };
template <class T> int d(const T *) { return 1; } template <class T> int d(const T &) { return 2; } int d(int (*)(int)) { return 3; }
template <class T> int e(T &&, S &&) { return 1; } template <class T> int e(int (*)(int), const Vt<T> &) { return 3; }
template <class T> int q(T, const T &) { return 2; } template <class T> int q(int, const T &) { return 5; }
int run() { if (q({1}, fn) != 5) return -1; short sh = 1; const int ci = 2; void *pv = 0; return d(pv) * 10 + e(sh, ci); }
