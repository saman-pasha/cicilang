// FLAGS: -w
extern "C" int printf(const char *, ...);
union U { int i; struct { unsigned a : 3, b : 5; }; struct { int p; union { int q; short r; }; }; } u; int *pp = &u.p; struct R { union { int k; struct { short lo, hi; }; }; int t; } r = {65537, 4}; class C { union { long l; struct { int x, y; }; }; public: C(int a) { x = a; y = a + 1; } int sum() { return x + y; } };
int main() { u.i = 0; u.a = 5; u.b = 3; printf("%d %d %d\n", u.i, *pp, (int)u.a); u.q = 9; U v = u; v.r = 2; U w = {29}; printf("%d %d %d %d\n", v.q, (int)sizeof(U), (int)w.a, (int)w.b); printf("%d %d %d %d\n", r.lo, r.hi, r.t, C(3).sum()); }
