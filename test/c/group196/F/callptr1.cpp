int g(int); int g(long); typedef double (*FP)(int); struct S { int a; } s; struct C { C(int); }; int k(int); typedef void (*VP)(int *, const char *); enum E { X };
struct H { FP f; VP v; }; int *ip; long *lp; const int *cp; VP vv; typedef void (&RI)(int &, S &); typedef void (*CC)(C, FP);
void a1(FP f) { f("x"); }
void a2(FP f) { f(nullptr); }
void a3(FP f) { f(s); }
void a4(FP f) { f(k); }
void a5(FP f) { f(ip); f(X); f(2.5); }
void b1(VP v) { v(lp, "x"); }
void b2(VP v) { v(cp, "x"); }
void b3(VP v) { v(ip, 3); }
void b4(VP v) { v(ip, ip); v(0, 0); v(nullptr, nullptr); }
void c1(H h) { h.f("x"); }
void c2(H *h) { h->v(lp, "x"); }
void c3() { vv(lp, "x"); }
void c4() { (*vv)(lp, "x"); }
void d1(RI r) { r(3, s); }
void d2(RI r) { int i = 0; r(i, S{1}); }
void d3(CC c) { c("x", nullptr); c(3, k); }
void d4(CC c) { c(3, g); }
void ff(int &); void (&grf)(int &) = ff; void d5() { grf(3); }
