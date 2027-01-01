extern "C" int printf(const char *, ...);
struct X1 { operator int() const { return 1; } }; struct Z1 { explicit Z1(int) { } Z1() { } }; struct G1 { int f1(Z1 &&) const { return 1; } int f1(const X1 &) { return 4; } };
template <class Q1> int t1(Q1 q1) { if constexpr (requires { q1.f1({1}); }) return q1.f1({1}); else return -1; } int go1() { return t1(G1{}) + 1; }
struct X2 { operator int() const { return 1; } }; struct G2 { int f2(const char *) const { return 1; } int f2(const X2 &) { return 4; } };
template <class Q2> int t2(Q2 q2) { if constexpr (requires { q2.f2({1}); }) return q2.f2({1}); else return -1; } int go2() { return t2(G2{}) + 1; }
struct X3 { operator int() const { return 1; } }; struct Z3 { Z3(int) { } Z3() { } }; struct G3 { int f3(Z3 &&) const { return 1; } int f3(const X3 &) { return 4; } };
template <class Q3> int t3(Q3 q3) { if constexpr (requires { q3.f3({1}); }) return q3.f3({1}); else return -1; } int go3() { return t3(G3{}) - 1; }
struct Z4 { explicit Z4(int) { } Z4(long) { } }; struct G4 { int f4(Z4) const { return 1; } int f4(const char *) const { return 2; } }; int go4() { G4 g4; return g4.f4({1l}) - 1; }
enum class F5 { f0_5 }; struct G5 { template <class R5, class... A5> G5(R5 (*)(A5...)) : v5(1) { } template <class... T5> G5(T5 &&...) : v5(2) { } explicit G5(F5 &&) : v5(3) { } int v5; static int take5(G5 q5) { return q5.v5; } static int xtake5(G5 &&q5) { return q5.v5; } };
int go5() { return G5::xtake5({1.5}) - 2; }
struct G6 { template <class... T6> G6(T6 &&...) : v6(2) { } int v6; static int xtake6(G6 &&q6) { return q6.v6; } }; int go6() { return G6::xtake6({1.5}) - 2 + G6::xtake6({}) - 2 + G6::xtake6({1, 2}) - 2; }
struct G7 { template <class T7> G7(T7 &&) : v7(2) { } int v7; static int xtake7(G7 &&q7) { return q7.v7; } static int take7(G7 q7) { return q7.v7; } }; int go7() { return G7::xtake7({1.5}) - 2 + G7::take7({1.5}) - 2; }
struct G8 { template <class T8> G8(T8) : v8(2) { } int v8; }; int f8(G8 q8) { return q8.v8; } int f8(int *) { return 3; } int go8() { return f8({1.5}) - 2 + f8(1.5) - 2; }
struct B9 { int bm9 = 0; }; struct D9 : B9 { int dm9 = 0; }; template <class T9> int f9(const T9 &, int D9::*) { return 3; } int f9(...) { return 99; } template <class T9> int g9(T9, int *) { return 1; } int g9(...) { return 2; } template <class T9> int h9(T9, int B9::*) { return 1; } int h9(...) { return 2; }
int go9() { long lo9 = 1; B9 b9; return f9(lo9, nullptr) - 3 + f9(&b9, 0) - 3 + g9(1, nullptr) - 1 + g9(1, 0) - 1 + h9(1, &B9::bm9) - 1 + f9(1, &B9::bm9) - 3; }
struct B10 { int bm10 = 0; }; struct D10 : B10 { int dm10 = 0; }; struct G10 { template <class T10> G10(const T10 &, int D10::*) : v10(3) { } G10(...) : v10(99) { } int v10; template <class T10> int m10(T10, int D10::*) { return 1; } int m10(...) { return 2; } };
int go10() { long lo10 = 1; B10 b10; G10 x10(lo10, nullptr), y10(&b10, 0), z10(1, &B10::bm10), w10(1, &D10::dm10); return x10.v10 - 3 + y10.v10 - 3 + z10.v10 - 3 + w10.v10 - 3 + x10.m10(1, nullptr) - 1 + x10.m10(1, &B10::bm10) - 1; }
struct S11 { }; struct G11 { static int f11(S11) { return 1; } static int f11(bool &) { return 2; } static int f11(int S11::*) { return 3; } template <class T11> static int f11(const T11 &) { return 4; } };
template <class Q11> int t11(Q11) { if constexpr (requires { Q11::f11({}); }) return Q11::f11({}); else return -1; } int go11() { return t11(G11{}) + 1; }
struct S12 { }; int f12(S12) { return 1; } int f12(int S12::*) { return 3; } int go12() { return f12({}); }
struct S13 { }; int f13(S13) { return 1; } int f13(int *) { return 3; } int go13() { return f13({}); }
struct S14 { int a14; }; int f14(S14) { return 1; } int f14(int *) { return 3; } int go14() { return f14({}) - 3; }
struct S15 { S15() { } }; int f15(S15) { return 1; } int f15(int *) { return 3; } int g15(S15) { return 1; } int g15(...) { return 2; } int go15() { return f15({}) - 3 + g15({}) - 1; }
struct S16 { S16() = default; S16(int) { } }; int f16(const S16 &) { return 1; } int f16(bool &) { return 3; } int go16() { return f16({}) - 1; }
struct S17 { S17() { } S17(int) { } S17(const char *) { } }; struct Z17 { explicit Z17(int) { } Z17() { } template <class T17> Z17(T17 *) { } }; struct G17 { static int f17(const S17 &) { return 1; } static int f17(Z17) { return 2; } static int f17(int &&) { return 3; } };
template <class Q17> int t17(Q17) { if constexpr (requires { Q17::f17({}); }) return Q17::f17({}); else return -1; } template <class Q17> int u17(Q17) { if constexpr (requires { Q17::f17({1.5f}); }) return Q17::f17({1.5f}); else return -1; } int go17() { return t17(G17{}) - 3 + u17(G17{}) * 0; }
struct X18 { operator int() const { return 1; } }; struct G18 { G18(const X18 &) : v18(1) { } template <class... T18> G18(T18 &&...) : v18(2) { } int v18; }; int go18() { return G18({1, 2}).v18 - 2; }
struct X19 { operator int() const { return 1; } }; struct G19 { G19(const X19 &) : v19(1) { } template <class... T19> G19(T19 &&...) : v19(2) { } int v19; }; template <class Q19> int t19(Q19 *) { return Q19({1, 2}).v19; } int go19() { return t19((G19 *)nullptr) - 2; }
struct X20 { operator int() const { return 1; } }; struct G20 { G20(const X20 &) : v20(1) { } template <class... T20> G20(T20 &&...) : v20(2) { } int v20; }; template <class Q20> int t20(Q20 *) { if constexpr (requires { Q20({1, 2}); }) return 2; else return 1; } int go20() { return t20((G20 *)nullptr) - 2; }
struct G21 { G21(int, int) : v21(1) { } int v21; }; typedef G21 TG21; template <class Q21> int t21(Q21 *) { using U21 = Q21; return U21({1, 2}).v21 + TG21({1, 2}).v21; } int go21() { using LG21 = G21; return t21((G21 *)nullptr) - 2 + LG21({1, 2}).v21 - 1; }
struct S22 { }; int f22(int S22::*p22) { return p22 == nullptr ? 3 : 1; } struct H22 { H22(int S22::*) : v22(5) { } int v22; }; int go22() { int S22::*q22 = {}; int S22::*r22{}; H22 h22({}); return f22({}) - 3 + (q22 == nullptr ? 0 : 1) + (r22 == nullptr ? 0 : 1) + f22({nullptr}) - 3; }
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
  printf(" = %d\n", go13());
  printf(" = %d\n", go14());
  printf(" = %d\n", go15());
  printf(" = %d\n", go16());
  printf(" = %d\n", go17());
  printf(" = %d\n", go18());
  printf(" = %d\n", go19());
  printf(" = %d\n", go20());
  printf(" = %d\n", go21());
  printf(" = %d\n", go22());
}
