[[deprecated]] int old(); int x = old(); int y = old() + old();
[[deprecated("t")]] typedef int ot; ot z; ot z2, *z3;
struct [[deprecated]] Od { int a; }; Od od; int g(Od *p); int f() { Od l; return old() + l.a; }
struct S { [[deprecated]] int m; [[deprecated]] int f(); }; int h(S &s) { return s.m + s.f(); }
