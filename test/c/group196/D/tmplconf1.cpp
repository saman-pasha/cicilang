template <class T> T mx(T a, T b) { return a > b ? a : b; }
template <class T> T pr(T *a, T b) { return b; }
template <class T> T cr(const T &a, const T &b) { return b; }
int f() { return mx("a", 3); }
int g() { return mx("a", "bc") + mx("a", nullptr); }
int h() { return cr("a", "bc"); }
int i(int *p, double d) { return mx(p, d) + pr(p, d) + pr("a", 1); }
struct S { int a; }; typedef S *SP; typedef int I;
int j(S s, SP p, const S *q, I *r) { return mx(s, p) + mx(p, q) + mx(r, p) + pr(q, s) + pr(r, 2.5) + mx(&s, r); }
namespace n { struct U { }; } int k(n::U *u, int *r) { return mx(u, r); }
int l(S s, SP p, int i, long n) { return mx(p, &s, 1) + mx(p, i) + mx(n, s) + pr(p, s, 2); }
