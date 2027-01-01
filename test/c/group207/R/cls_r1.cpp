extern "C" int printf(const char *, ...);
struct M1_1 { virtual int nm1() { return 1; } }; struct M2_1 { virtual int nm1() { return 2; } };
struct J1 : M1_1, M2_1 {};
int go1() { J1 j1; M2_1 &r1 = j1; M1_1 &q1 = j1; return r1.nm1() * 10 + q1.nm1(); }
struct M1_2 { virtual int nm2() { return 1; } }; struct M2_2 { virtual int nm2() { return 2; } };
struct J2 : M1_2, M2_2 { int k2; }; struct K2 : J2 { int nm2() { return 3; } }; struct L2 : J2 { int z2; };
int go2() { J2 j2; K2 k2; L2 l2; M2_2 &r2 = j2; M1_2 &q2 = j2; M2_2 &r2_2 = k2; M2_2 &r3_2 = l2; M1_2 &q3_2 = l2; return r2.nm2() * 10 + q2.nm2() + r2_2.nm2() * 20 + r3_2.nm2() + q3_2.nm2(); }
struct M1_3 { virtual int nm3() { return 1; } virtual ~M1_3() {} }; struct M2_3 { virtual int nm3() { return 2; } virtual int o3() { return 4; } virtual ~M2_3() {} };
struct J3 : M1_3, virtual M2_3 {}; struct X3 { int nm3() { return 9; } }; struct Y3 : X3, M2_3 { };
int go3() { J3 j3; M2_3 &r3 = j3; M1_3 &q3 = j3; Y3 y3; M2_3 &s3 = y3; return r3.nm3() * 10 + q3.nm3() + r3.o3() + s3.nm3(); }
struct M1_4 { int a4 = 1; virtual int nm4() { return 1; } }; struct M2_4 { int b4 = 2; virtual int nm4() { return 2; } }; struct X4 { int x4 = 7; virtual int q4() { return 9; } };
struct J4 : M1_4, M2_4 { int c4 = 5; int nm4() { return 3 * c4; } }; struct Z4 : X4, J4 { int d4 = 4; };
int go4() { Z4 z4; M2_4 &r4 = z4; M1_4 &q4 = z4; J4 &j4 = z4; X4 &x4 = z4; return r4.nm4() + q4.nm4() + j4.nm4() + x4.q4(); }
struct M2_5 { int b5 = 2; virtual int nm5() { return b5; } virtual int o5() { return 1; } }; struct A5 : M2_5 { int nm5() { return 10 + b5; } }; struct B5 : M2_5 { int o5() { return 20 + b5; } }; struct C5 : A5, B5 { int k5 = 1; };
int go5() { C5 c5; ((A5 &)c5).b5 = 3; ((B5 &)c5).b5 = 4; M2_5 &p5 = (A5 &)c5; M2_5 &q5 = (B5 &)c5; return p5.nm5() + p5.o5() + q5.nm5() * 2 + q5.o5() * 3; }
struct M1_6 { virtual int nm6() { return 1; } }; struct M2_6 { virtual int nm6() { return 2; } }; struct M3_6 { virtual int nm6() { return 3; } int z6 = 8; };
struct J6 : M1_6, M2_6, M3_6 { }; struct K6 : J6 { int nm6() { return 5; } }; struct L6 : M3_6, J6 { };
int go6() { J6 j6; M3_6 &a6 = j6; M2_6 &b6 = j6; K6 k6; M3_6 &c6 = k6; L6 l6; M2_6 &d6 = l6; M1_6 &e6 = l6; return a6.nm6() * 100 + b6.nm6() * 10 + c6.nm6() + d6.nm6() * 20 + e6.nm6(); }
struct I7 { virtual int f7() = 0; virtual int g7() = 0; }; struct F7 { virtual int f7() { return 4; } }; struct H7 : F7, I7 { int f7() { return 6; } int g7() { return 7; } }; struct G7 : H7 { int g7() { return 8; } };
int go7() { G7 g7; I7 &i7 = g7; F7 &f7 = g7; H7 h7; I7 &k7 = h7; return i7.f7() * 10 + i7.g7() + f7.f7() + k7.g7(); }
struct A8 { int a8 = 1; virtual int f8() { return 1; } virtual int g8() { return 2; } }; struct B8 : virtual A8 { int f8() { return 10 + a8; } }; struct C8 : virtual A8 { int g8() { return 20 + a8; } }; struct D8 : B8, C8 { }; struct M8 { virtual int f8() { return 5; } virtual int g8() { return 6; } int m8 = 3; }; struct E8 : M8, D8 { }; struct F8 : D8, M8 { int f8() { return 30; } };
int go8() { D8 d8; A8 &x8 = d8; E8 e8; A8 &y8 = e8; M8 &z8 = e8; F8 f8; M8 &w8 = f8; A8 &v8 = f8; B8 &b8 = e8; C8 &c8 = e8; return x8.f8() + x8.g8() + y8.f8() + y8.g8() + z8.f8() * 2 + z8.g8() + w8.f8() + w8.g8() + v8.f8() + v8.g8() + b8.f8() + b8.g8() + c8.f8() + c8.g8(); }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
  printf(" = %d\n", go5());
  printf(" = %d\n", go6());
  printf(" = %d\n", go7());
  printf(" = %d\n", go8());
}
