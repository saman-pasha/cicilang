int fp(int (*)(int)); int fq(int (*)(int)); int fq(char); int fr(void *); int fr(int *); int fs(char *);
int m(int *p, const char *q) { int ar[3]; char ca[2]; fp(ar); fq(ar); fr(ar); fp(p); fq(p); fs(ar); fs("x"); fp(ca); int (*g)(int) = ar; g = p; return 0; }
struct S { int k; }; struct B {}; int fv(const B *, int (*)(int)); int fv(S &&); int fw(const B *);
int n(S s, B b) { int ar[3]; fv(&b, ar); fw(&s); fw(&b); return 0; }
struct M { int f(int (*)(int)); int g(int (*)(int)); int g(char); M(int (*)(int), int); static int h(void (*)()); }; typedef int Fn(int); int fz(Fn *); int fy(int (&)(int));
void o(M m, Fn f) { int ar[2]; m.f(ar); m.g(ar); M n(ar, 1); M::h(ar); fz(ar); fy(ar); m.f(f); M p = { ar, 2 }; int (*t[2])(int) = { ar, f }; }
