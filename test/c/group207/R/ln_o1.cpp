struct S { int k; }; int g(int);
int f1(S s, int *p) { int a = g(p) + a[1]; return a; }
int f2(S s) { int a = a[1]; return a; }
int f3(S s) { return g(1, 2) + static_cast<int>(s); }
int f4(S s) { return g(1, 2) + (int)s; }
int f5(S s) { return s.k() + (int)s; }
int f6(S s) { return s.k() + -s; }
struct T { int k; T(int); };
int f7(int *p) { T t = g(p) + t.q; T u(g(p), u.k, u.z); S w = { g(p), w.zz }; int *q = g(p) + *q + q->x; return t.k; }
int f8(int *p) { int a = 1; { int a = g(p) + a[2]; return a; } }
