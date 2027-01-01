#include <initializer_list>
extern "C" int printf(const char *, ...);
struct L1 { int k1; L1(std::initializer_list<int> l1) : k1(7 + l1.size()) {} L1() : k1(1) {} };
int go1() { L1 *p1 = new L1[3]{{1}, {2, 3}}; int r1 = p1[1].k1 * 10 + p1[0].k1 + p1[2].k1; delete[] p1; L1 a1[2]{{1, 2, 3}, {}}; return r1 + a1[0].k1 + a1[1].k1; }
struct L2 { int k2; L2(std::initializer_list<int> l2) : k2(7 + l2.size()) {} };
int go2() { L2 *p2 = new L2[2]{{1}, {2, 3}}; int r2 = p2[1].k2 * 10 + p2[0].k2; delete[] p2; return r2; }
struct L3 { int k3; L3(std::initializer_list<int> l3) : k3(7 + l3.size()) {} L3() : k3(1) {} };
int go3() { L3 a3[2]{{1, 2, 3}, {}}; return a3[0].k3 + a3[1].k3; }
struct L4 { int k4; L4(std::initializer_list<int> l4) : k4(7 + l4.size()) {} L4() : k4(1) {} };
int go4() { L4 *p4 = new L4[3]{{1}, {2, 3}}; int r4 = p4[1].k4 * 10 + p4[0].k4 + p4[2].k4; delete[] p4; return r4; }
struct L5 { int k5; L5(std::initializer_list<int> l5) : k5(7 + l5.size()) {} L5() : k5(1) {} }; struct M5 { L5 a5, b5; }; int f5(L5 l5) { return l5.k5; } L5 g5() { return {}; } struct N5 { int k5; N5(std::initializer_list<int> l5) : k5(7 + l5.size()) {} };
int go5() { L5 a5[2]{{1, 2, 3}, {}}; M5 m5{{}, {4}}; L5 x5{}; L5 y5 = {}; L5 z5({}); N5 n5{}; N5 q5[2] = {{}, {1}}; return a5[0].k5 + a5[1].k5 * 2 + m5.a5.k5 * 4 + m5.b5.k5 + f5({}) * 8 + f5({2}) + g5().k5 * 16 + x5.k5 + y5.k5 + z5.k5 + n5.k5 + q5[0].k5 + q5[1].k5; }
struct L6 { int k6; L6(std::initializer_list<int> l6) : k6(7 + l6.size()) {} L6() : k6(1) {} }; struct M6 { L6 a6, b6; };
int go6() { L6 a6[2]{{1, 2, 3}, {}}; M6 m6{{}, {4}}; L6 x6{}; L6 y6 = {}; return a6[0].k6 + a6[1].k6 * 2 + m6.a6.k6 * 4 + m6.b6.k6 + x6.k6 + y6.k6; }
struct L7 { int k7; L7(std::initializer_list<int> l7) : k7(7 + l7.size()) {} L7() : k7(1) {} }; int f7(L7 l7) { return l7.k7; } L7 g7() { return {}; }
int go7() { return f7({2}) + g7().k7 * 16; }
struct L8 { int k8; L8(std::initializer_list<int> l8) : k8(7 + l8.size()) {} L8() : k8(1) {} }; int f8(L8 l8) { return l8.k8; }
int go8() { return f8({}); }
struct L9 { int k9; L9(std::initializer_list<int> l9) : k9(7 + l9.size()) {} L9() : k9(1) {} }; struct N9 { int k9; N9(std::initializer_list<int> l9) : k9(7 + l9.size()) {} };
int go9() { L9 z9({}); N9 n9{}; N9 q9[2] = {{}, {1}}; return z9.k9 + n9.k9 + q9[0].k9 + q9[1].k9; }
struct L10 { int k10; L10(std::initializer_list<int> l10) : k10(7 + l10.size()) {} L10() : k10(1) {} }; int f10(L10 l10) { return l10.k10; }
int go10() { return f10({2}); }
struct L11 { int k11; L11(std::initializer_list<int> l11) : k11(7 + l11.size()) {} }; int f11(L11 l11) { return l11.k11; }
int go11() { return f11({2}); }
struct L12 { int k12; L12(std::initializer_list<int> l12) : k12(7 + l12.size()) {} L12() : k12(1) {} }; int f12(const L12 &l12) { return l12.k12; }
int go12() { return f12({2, 3}); }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
  printf(" = %d\n", go5());
  printf(" = %d\n", go6());
  printf(" = %d\n", go7());
  printf(" = %d\n", go8());
  printf(" = %d\n", go9());
  printf(" = %d\n", go10());
  printf(" = %d\n", go11());
  printf(" = %d\n", go12());
}
