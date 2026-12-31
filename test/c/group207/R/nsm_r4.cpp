extern "C" int printf(const char *, ...);
struct Q1 { static void set1(int*t1){ *t1=5; } static void put1(int &) {} typedef int T1; static int map1; static int vector1(int *p1) { return *p1; } }; int Q1::map1 = 3;
int go1(){ int r1=4; Q1::set1(&r1); Q1::put1(r1); int k1 = 2; Q1::map1 * k1; Q1::vector1(&r1); Q1::T1 *p1 = &r1; Q1::T1 (*q1) = &k1; Q1::T1(z1); z1 = 1; return r1 + *p1 + *q1 + z1 + Q1::vector1(&k1); }
namespace n2 { typedef int T2; struct P2 { int a2 = 3; P2() {} P2(int k2) : a2(k2) {} }; int f2(int x2) { return x2; } int T2_2 = 1; } struct Q2 { typedef int T2; static int f2(int x2) { return x2; } struct R2 { int q2; }; };
int go2(){ int w2 = 2; Q2::T2(z2); z2 = 1; n2::T2(y2) = 4; n2::P2(p2); n2::P2(arr2)[2]; Q2::f2(w2); n2::f2(w2); Q2::R2(r2); r2.q2 = 5; n2::T2 *q2 = &w2; Q2::T2(v2){9}; return z2 + y2 + p2.a2 + arr2[1].a2 + r2.q2 + *q2 + v2; }
int go3(){ int y3=5; typedef int I3; { int I3=2; int z3=I3*y3; I3 * y3; return z3; } }
typedef int I4; struct S4 { int I4; int f4(int y4) { return I4 * y4; } }; int go4(){ int y4=5; int z4; { double I4 = 2; z4 = I4 * y4; (I4)*y4; } I4 *p4 = &z4; { extern int I4; } return z4 + *p4; } 
int go5(){ int y5=5; typedef int I5; for (int I5 = 1; I5 < 2; I5++) { y5 = I5*y5; } if (int I5 = 2) { y5 = I5*y5; } auto f5 = [](int I5, int y5) { return I5 * y5; }; { struct T5 { int a5; }; int T5 = 3; y5 += T5*y5; struct T5 t5; t5.a5 = 1; y5 += t5.a5; } I5 q5 = 3; return y5 + f5(2, 3) + q5; }
int go6(){ int y6=5; typedef int I6; for (int I6 = 1; I6 < 2; I6++) { y6 = I6*y6; } return y6; }
int go7(){ int y7=5; typedef int I7; if (int I7 = 2) { y7 = I7*y7; } return y7; }
int go8(){ int y8=5; typedef int I8; auto f8 = [](int I8, int y8) { return I8 * y8; }; return f8(2, 3); }
int go9(){ int y9=5; struct T9 { int a9; }; int T9 = 3; y9 += T9*y9; struct T9 t9; t9.a9 = 1; y9 += t9.a9; return y9; }
int go10(){ int y10=5; { struct T10 { int a10; }; T10 q10; q10.a10 = 2; { int T10 = 3; y10 += T10*y10; struct T10 t10; t10.a10 = 1; y10 += t10.a10; } y10 += q10.a10; } return y10; }
struct T11 { int a11; }; int f11(int T11, int y11) { return T11 * y11; } int go11(){ int y11=5; int T11 = 3; y11 += T11*y11; struct T11 t11; t11.a11 = 1; y11 += t11.a11; return y11 + f11(1, 2); }
int go12(){ int y12=5; typedef int I12; for (int I12 = 1; I12 < 2; I12++) { y12 = I12*y12; } I12 q12 = 3; return y12 + q12; }
int go13(){ int y13=5; typedef int I13; if (int I13 = 2) { y13 = I13*y13; } I13 q13 = 3; return y13 + q13; }
int go14(){ int y14=5; typedef int I14; auto f14 = [](int I14, int y14) { return I14 * y14; }; I14 q14 = 3; return f14(2, 3) + q14; }
int go15(){ int y15=5; typedef int I15; { int I15 = 3; y15 += I15; } I15 q15 = 3; return y15 + q15; }
typedef int I16; int go16(){ int y16=5; { int I16 = 3; y16 += I16; } for (int I16 = 1; I16 < 2; I16++) { y16 = I16*y16; } I16 q16 = 3; if (int I16 = 2) { y16 = I16*y16; } I16 r16 = 3; return y16 + q16 + r16; }
int g17() { return 3; } struct P17 { int a17, b17; }; typedef double D17;
int go17(){ double m17 = 0.5; if (int m17 = 1) { m17++; } auto k17 = m17; printf("%g\n", k17); while (int m17 = 0) { } auto k2_17 = m17; switch (int m17 = g17()) { case 3: m17++; } auto k3_17 = m17; if (int m17 = 2; m17 > 1) { } auto k4_17 = m17; if (D17 m17 = 2) { } auto k5_17 = m17; if (auto [m17, n17] = P17{1, 2}; m17) { } auto k6_17 = m17; switch (int m17 = 1; m17) { default: ; } auto k7_17 = m17; if constexpr (int m17 = 1; true) { } auto k8_17 = m17; printf("%g %g %g %g %g %g %g\n", k2_17, k3_17, k4_17, k5_17, k6_17, k7_17, k8_17); return 0; }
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
}
