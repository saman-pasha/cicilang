extern "C" int printf(const char *, ...);
union W1 { long l1; const char *s1; int kind1 = 0; W1(const char *p1) : s1(p1) {} W1() {} W1(int) : l1(9) {} };
int go1() { W1 w1("abc"); W1 v1; W1 x1(1); return w1.s1[1] + v1.kind1 + x1.l1; }
struct S2 { union { int a2 = 1; float b2; long c2; }; int d2 = 3; S2() : b2(2.5f) {} S2(int) {} S2(long) : c2(7), d2(4) {} };
int go2() { S2 s2; S2 t2(1); S2 u2(2L); return (int)(s2.b2 * 10) + s2.d2 + t2.a2 * 50 + t2.d2 + u2.c2 * 2 + u2.d2; }
int go3() { union { int g3 = 3; float f3; } u3; struct { int a3 = 4; int b3; } v3; union { int h3; long k3 = 5; } w3; return u3.g3 * 10 + v3.a3 + w3.k3; }
int go4() { union { int g4 = 3; float f4; } u4; return u4.g4; }
int go5() { struct { int a5 = 4; int b5; } v5; return v5.a5; }
int go6() { union { int h6; long k6 = 5; } w6; return w6.k6; }
union { int g7 = 3; float f7; } u7;
int go7() { return u7.g7; }
struct { int a8 = 4; } v8; 
int go8() { return v8.a8; }
union N9 { int g9 = 8; float f9; }; N9 n9; N9 m9{}; N9 o9{2};
int go9() { return n9.g9 * 10 + m9.g9 + o9.g9; }
union N10 { int g10 = 8; float f10; };
int go10() { N10 p10; N10 r10{}; N10 *t10 = new N10; N10 z10 = N10(); int s10 = t10->g10; delete t10; return p10.g10 * 10 + r10.g10 + s10 + z10.g10; }
int go11() { union N11 { int g11 = 8; float f11; }; N11 p11; N11 q11{}; N11 r11{3}; N11 *t11 = new N11; int s11 = t11->g11; delete t11; return p11.g11 * 10 + q11.g11 + r11.g11 + s11; }
int go12() { struct S12 { union { int g12 = 8; float f12; }; int k12 = 2; }; S12 p12; S12 q12{}; return p12.g12 * 10 + q12.g12 + q12.k12; }
union N13 { int g13 = 8; float f13; }; N13 o13{2};
int go13() { return o13.g13; }
union N14 { int g14 = 8; float f14; };
int go14() { N14 o14{2}; N14 p14 = {3}; N14 q14{.f14 = 1.5f}; return o14.g14 * 10 + p14.g14 + (int)(q14.f14 * 2); }
struct A15 { int a15 = 5; }; struct C15 : A15 { operator A15 &() { return *this; } operator C15 &() { return *this; } operator const A15 *() { return nullptr; } };
int f15(A15 &a15) { return a15.a15; } int g15(const A15 &a15) { return a15.a15; } int go15() { C15 c15; A15 &r15 = c15; C15 &s15 = c15; A15 t15 = c15; const A15 &u15 = c15; return r15.a15 + s15.a15 + t15.a15 + u15.a15 + f15(c15) + g15(c15) + g15(C15()) + static_cast<A15 &>(c15).a15; }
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
}
