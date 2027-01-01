extern "C" int printf(const char *, ...);
namespace n1_1 { template <class T1> struct G1 { static int c1; static T1 t1; }; template <class T1> int G1<T1>::c1 = 3; template <class T1> T1 G1<T1>::t1(c1); } int go1() { return n1_1::G1<int>::t1 - 3; }
namespace n1_2 { template <class T2> struct G2 { static int c2; static T2 t2; }; template <class T2> int G2<T2>::c2 = 3; template <class T2> T2 G2<T2>::t2 = c2; } int go2() { return n1_2::G2<int>::t2 - 3; }
namespace n1_3 { template <class T3> struct G3 { static int c3; static T3 t3; }; template <class T3> int G3<T3>::c3 = 3; template <class T3> T3 G3<T3>::t3{c3}; } int go3() { return n1_3::G3<int>::t3 - 3; }
namespace n1_4 { struct G4 { static int c4; static int t4; }; int G4::c4 = 3; int G4::t4(c4); } int go4() { return n1_4::G4::t4 - 3; }
namespace n1_5 { template <class T5> struct G5 { static T5 t5(int); static int c5; }; template <class T5> int G5<T5>::c5 = 3; template <class T5> T5 G5<T5>::t5(int c5) { return c5; } } int go5() { return n1_5::G5<int>::t5(3) - 3; }
template <class T6> struct G6 { static int c6; static T6 t6; }; template <class T6> int G6<T6>::c6 = 3; template <class T6> T6 G6<T6>::t6(c6); int go6() { return G6<int>::t6 - 3; }
int two7() { return 2; } double half7() { return 0.5; } template <class T7> struct G7 { static int c7; static T7 t7; static double d7, e7; static T7 *p7; static const int k7; static inline double w7{half7()}; static inline int z7(int a7) { return a7; } };
template <class T7> int G7<T7>::c7(two7()); template <class T7> T7 G7<T7>::t7{c7}; template <class T7> double G7<T7>::d7(half7()); template <class T7> double G7<T7>::e7{d7}; template <class T7> T7 *G7<T7>::p7(&t7); template <class T7> const int G7<T7>::k7(5);
int go7() { return G7<int>::t7 * 100 + int(G7<int>::d7 * 10 + G7<int>::e7 * 10) + *G7<int>::p7 + G7<int>::k7 + int(G7<int>::w7 * 2) - 218; }
template <class T8> struct G8 { static int c8; static T8 t8; }; template <class T8> int G8<T8>::c8(3); template <class T8> T8 G8<T8>::t8(c8); int go8() { return G8<int>::t8 + int(G8<double>::t8) - 6; }
int two9() { return 2; } struct G9 { static int c9; static long t9; static double d9, e9; static int *p9; static inline int q9{two9()}; }; int G9::c9(two9()); long G9::t9{c9}; double G9::d9(c9); double G9::e9{0.5f}; int *G9::p9(&c9); int go9() { return G9::t9 + G9::d9 + int(G9::e9 * 2) + *G9::p9 + G9::q9 - 9; }
namespace n9_10 { struct K10 { static int a10[]; static int z10; }; int K10::a10[3] = {1, 2};
 int K10::z10 = sizeof(a10) / sizeof(a10[0]); }
namespace n17_10 { extern int a10[]; int a10[3] = {1, 2};
 int w10 = sizeof(a10) / sizeof(a10[0]); }
int go10() { return n9_10::K10::z10 + n17_10::w10 - 6; }
namespace n9_11 { struct K11 { static int a11[]; static int z11; }; int K11::a11[3] = {1, 2};
 int K11::z11 = sizeof(a11) / sizeof(a11[0]); }
namespace n17_11 { int a11[4] = {1, 2};
 int w11 = sizeof(a11) / sizeof(a11[0]); }
int go11() { return n9_11::K11::z11 + n17_11::w11 - 7; }
struct K12 { static int a12[]; static int z12; }; int K12::a12[3] = {1, 2};
 int K12::z12 = sizeof(a12) / sizeof(a12[0]);
namespace n17_12 { extern int a12[]; int a12[4] = {1, 2};
 int w12 = sizeof(a12) / sizeof(a12[0]); }
int go12() { return K12::z12 + n17_12::w12 - 7; }
namespace n17_13 { extern int a13[]; int a13[4] = {1, 2};
 int w13 = sizeof(a13) / sizeof(a13[0]); }
struct K13 { static int a13[]; static int z13; }; int K13::a13[3] = {1, 2};
 int K13::z13 = sizeof(a13) / sizeof(a13[0]);
int go13() { return K13::z13 + n17_13::w13 - 7; }
extern int a14[]; int a14[4] = {1, 2};
 int w14 = sizeof(a14) / sizeof(a14[0]);
struct K14 { static int a14[]; static int z14; }; int K14::a14[3] = {1, 2};
 int K14::z14 = sizeof(a14) / sizeof(a14[0]);
int go14() { return K14::z14 + w14 - 7; }
struct K15 { static int a15[]; }; int K15::a15[3] = {1, 2};
namespace n18_15 { extern int a15[]; int a15[3] = {1, 2}; }
int go15() { int s15 = 0; for (int x15 : K15::a15) s15 += x15; return s15 - 3; }
struct K16 { static int a16[]; }; int K16::a16[3] = {1, 2};
namespace n18_16 { extern int a16[]; int a16[3] = {1, 2}; }
int go16() { int (&r16)[3] = K16::a16; return r16[1] - 2; }
struct K17 { static int a17[]; }; int K17::a17[3] = {1, 2};
extern int a17[]; int a17[3] = {1, 2};
int go17() { auto &r17 = K17::a17; return r17[1] - 2 + sizeof(r17) - 12; }
struct K18 { static int a18[]; }; int K18::a18[3] = {1, 2};
extern int b18[]; int b18[3] = {1, 2};
int go18() { int s18 = 0; for (int x18 : K18::a18) s18 += x18; return s18 - 3; }
struct K19 { static int a19[]; }; int K19::a19[3] = {1, 2};
int go19() { int s19 = 0; for (int x19 : K19::a19) s19 += x19; return s19 - 3; }
namespace n17_20 { namespace n20 { extern const char t20[]; const char t20[] = "abcd"; int q20 = sizeof(t20); } }
namespace n20_20 { namespace n20 { extern int t20[]; } int n20::t20[2]; int q20 = sizeof(n20::t20); extern int u20[4]; extern int u20[]; int z20 = sizeof(u20); int u20[4]; }
int go20() { return n17_20::n20::q20 - 5 + n20_20::q20 - 8 + n20_20::z20 - 16; }
extern int u21[]; namespace a21 { extern int u21[]; int u21[3]; int p21 = sizeof(u21); } namespace b21 { extern int u21[]; int u21[7]; int p21 = sizeof(u21); } int u21[9]; int p21 = sizeof(u21);
extern "C" { extern int w21[]; int w21[2]; } namespace c21 { extern int w21[]; int w21[5]; int p21 = sizeof(w21); } int q21 = sizeof(w21);
int go21() { return a21::p21 + b21::p21 + p21 + c21::p21 + q21 - 76 - 20 - 8; }
extern "C" { int w22 = 2; int g22() { return 1; } struct S22 { int a22; }; } namespace c22 { int w22 = 5; int g22() { return 3; } struct S22 { int a22, b22; }; int p22 = sizeof(S22) + w22 + g22(); } int go22() { return w22 + c22::w22 + c22::g22() + g22() + c22::p22 + sizeof(S22) - 31; }
extern "C" { int w23 = 2; } namespace c23 { int w23 = 5; int p23 = w23; } int go23() { return w23 + c23::w23 + c23::p23 - 12; }
extern "C" int w24 = 2; namespace c24 { int w24 = 5; int p24 = w24; } int go24() { return w24 + c24::w24 + c24::p24 - 12; }
namespace c25 { int w25 = 5; int p25 = w25; } extern "C" { int w25 = 2; } int go25() { return w25 + c25::w25 + c25::p25 - 12; }
extern "C++" { int w26 = 2; } namespace c26 { int w26 = 5; int p26 = w26; } int go26() { return w26 + c26::w26 + c26::p26 - 12; }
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
  printf(" = %d\n", go23());
  printf(" = %d\n", go24());
  printf(" = %d\n", go25());
  printf(" = %d\n", go26());
}
