extern "C" int printf(const char *, ...);
struct W1 { struct I1; int get1(); }; template <class T1> struct K1 { T1 a1 = 5; int f1() { return a1 + 1; } }; struct W1::I1 { K1<int> k1; int g1() { return k1.f1(); } };
int W1::get1() { I1 i1; return i1.g1(); }
int go1() { W1 w1; return w1.get1(); }
struct W2 { struct I2; int get2(); }; template <class T2> int kf2(T2 t2) { return t2 * 2; } struct W2::I2 { int k2 = 4; int g2(); static int s2; ~I2() { s2++; } };
int W2::I2::g2() { return kf2(k2); } int W2::I2::s2 = 3; int W2::get2() { int r2; { I2 i2; r2 = i2.g2(); } return r2 + I2::s2; }
int go2() { W2 w2; return w2.get2(); }
struct W3 { struct I3; int get3(); }; struct Bs3 { virtual int v3() { return 3; } virtual ~Bs3() {} }; struct W3::I3 : Bs3 { int v3() override { return 9; } };
int W3::get3() { I3 i3; Bs3 *b3 = &i3; return b3->v3(); }
int go3() { W3 w3; return w3.get3(); }
namespace q4 { struct W4 { struct I4; class J4; union U4; int get4(); }; template <class T4> struct K4 { T4 a4 = 5; int f4() { return a4 + 1; } }; }
namespace q4 { struct W4::I4 { K4<int> k4; int g4() { return k4.f4(); } }; class W4::J4 { friend struct W4; K4<char> c4; }; union W4::U4 { K4<int> k4; int z4; U4() : z4(3) {} }; int W4::get4() { I4 i4; J4 j4; U4 u4; return i4.g4() + j4.c4.f4() + u4.z4; } }
int go4() { q4::W4 w4; return w4.get4(); }
namespace q5 { struct W5 { struct I5; int get5(); }; enum E5 { A5 = 4 }; int z5 = 5; }
struct q5::W5::I5 { int k5 = A5 + z5; int g5(int n5 = z5) { return k5 + n5; } }; int q5::W5::get5() { I5 i5; return i5.g5() + i5.g5(1); }
int go5() { q5::W5 w5; return w5.get5(); }
struct Fn6 { template<class T6> operator T6 *() const { return nullptr; } }; struct S6 { int a6; };
int go6() { Fn6 n6; int *m6 = n6; S6 *p6 = n6; return (m6 == nullptr) + (p6 == nullptr); }
struct T7 { int i7; constexpr T7(int x7) : i7(x7) {} constexpr T7(const T7 &o7) : i7(o7.i7 + 1) {} };
struct F7 { T7 a7; constexpr F7(T7 x7) : a7(x7) {} }; constexpr int f7() { F7 g7(1); F7 h7 = g7; return g7.a7.i7 * 10 + h7.a7.i7; } static_assert(f7() == 23);
int go7() { F7 g7(1); F7 h7 = g7; return f7() + h7.a7.i7; }
struct S8 { int a8; }; struct Fn8 { operator int S8::*() const { return &S8::a8; } }; 
int go8() { Fn8 n8; int S8::*m8 = n8; S8 s8{4}; return s8.*m8; }
struct S9 { int a9; }; struct Fn9 { template <class T9> operator T9 S9::*() const { return nullptr; } }; 
int go9() { Fn9 n9; int S9::*m9 = n9; return m9 == nullptr; }
struct S10 { int a10; }; struct Fn10 { template <class C10> operator int C10::*() const { return nullptr; } }; 
int go10() { Fn10 n10; int S10::*m10 = n10; return m10 == nullptr; }
struct S11 { int a11; int f11() { return 1; } }; struct Fn11 { template <class T11, class C11> operator T11 C11::*() const { return nullptr; } }; int g11(int (S11::*p11)()) { return p11 == nullptr; }
int go11() { return g11(Fn11()); }
struct S12 { int k12; }; template<class C12, class T12> T12 g12(const C12 &a12, T12 C12::*m12) { return a12.*m12; }
int go12() { S12 x12{1}; return g12(x12, &S12::k12); }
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
