namespace n { struct U { }; inline int g(const n::U &) { return 1; } int g2(n::U);
 }
int o(int);
int o(const n::U &, int);
struct G {  }; inline int f(const ::G &) { return 12; } struct V5 { int k; template <class T> int operator()(T *p) { return 1; } int operator()(V5 b) { return 1; } int operator()(int a, int b) { return 1; } };
int r1() { int (*pf)(long) = f; return pf(1L); }
int r2() { int (*pf)(long) = n::g; return pf(1L); }
int r3() { int (*pf)(int) = n::g2; return pf(1); }
int r4() { int (*pf)(long) = o; return pf(1); }
int r5() { V5 v; return v(3); }
int r6() { int (*pf)(const ::G &) = f; return pf(G()); }
