#include <cstdlib>
extern "C" int printf(const char *, ...);
int iw_first = iw_undeclared;   // an error of the file first, after which the check goes on from one function to the next
struct C1 { int *q1; explicit C1(int &a1) : q1(&a1) {} }; C1 g1() { int x1 = 3; return C1(x1); } int go1() { return *g1().q1; }
struct C2 { int *q2; explicit C2(int &a2) : q2(&a2) {} }; C2 g2() { int x2 = 3; C2 c2(x2); return c2; } int go2() { return *g2().q2; }
struct C3 { int *q3; explicit C3(int *a3) : q3(a3) {} }; C3 g3() { int x3 = 3; C3 c3(&x3); return c3; } int go3() { return *g3().q3; }
struct S4 { int &r4; }; S4 f4() { int x4 = 3; return S4{x4}; } int go4() { return f4().r4; }
struct S5 { int &r5; }; S5 f2_5() { int x5 = 3; S5 s5{x5}; return s5; } int go5() { return f2_5().r5; }
struct S6 { int &r6; }; S6 f3_6() { int x6 = 3; return {x6}; } int go6() { return f3_6().r6; }
struct C7 { int &r7; explicit C7(int &a7) : r7(a7) {} }; C7 g7() { int x7 = 3; return C7(x7); } int go7() { return g7().r7; }
struct C8 { int &r8; explicit C8(int &a8) : r8(a8) {} }; C8 g2_8() { int x8 = 3; C8 c8(x8); return c8; } int go8() { return g2_8().r8; }
auto add9(const char *b9) { return [b9](const char *c9) { return b9[0] + c9[0]; }; } auto f9() { char w9[2] = {'b', 0}; return add9(w9); }
int go9() { return f9()("c") - 197; }
auto g10(int &x10) { return [&x10](int y10) { return x10 += y10; }; } auto f10() { int k10 = 1; return g10(k10); }
int go10() { return f10()(2); }
auto h11(int *x11) { return [x11](int y11) { return *x11 += y11; }; } auto f11() { int k11 = 1; auto l11 = h11(&k11); return l11; }
int go11() { return f11()(2); }
auto h12(int *x12) { return [x12](int y12) { return *x12 += y12; }; }
int go12() { int *p12 = (int *)malloc(4); *p12 = 1; auto l12 = h12(p12); free(p12); return l12(2); }
int main() { return 0; }
