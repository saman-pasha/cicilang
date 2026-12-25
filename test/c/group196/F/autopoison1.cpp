long *g();
int f() { int a[4]; int *p = a; auto d = p - g(); auto e = p + g(); return (int)(d + e); }
int f2() { int a[4]; int *p = a; auto d = p - g(); return (int)d; }
int f3() { int a[4]; int *p = a; auto d = p + g(); int k = d; d = 1; return *d; }
struct C { C(); };
int f4(C c) { auto x = c + 1; int *q = x; auto y = -c; return y; }
int f5(C c) { int x = c + 1; int *q = x; return x; }
int f6(C c) { auto d = nosuch; int *q = d; return (int)d; }
