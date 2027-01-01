extern "C" int printf(const char *, ...);
struct Out1 { struct B1 { typedef int it1; virtual int f1(it1) { return 1; } }; struct D1 : B1 { int f1(it1) override { return 2; } }; struct E1 : B1 { int f1(it1 k1) { return k1; } }; int g1() { struct L1 : B1 { int f1(it1) override { return 5; } }; L1 l1; B1 &b1 = l1; return b1.f1(0); } };
int go1() { Out1::D1 d1; Out1::B1 &b1 = d1; Out1::E1 e1; Out1::B1 &c1 = e1; return b1.f1(1) * 10 + c1.f1(7) + Out1().g1() * 100 - 400; }
struct Str2 { ~Str2(); int v2; }; Str2::~Str2() { }
template<class A2> class Fn2 { struct B2 { typedef A2 at2; virtual int call2(A2)=0; };
 template<class F2> struct I2 : B2 { int call2(typename B2::at2 a2) override { return a2.v2; } };
 public: int r2; template<class F2> Fn2(F2 f2) { I2<F2> i2; B2 &b2 = i2; Str2 s2; s2.v2 = f2; r2 = b2.call2(s2); } };
int go2(){ Fn2<Str2> g2=3; return g2.r2; }
struct Str3 { int v3; };
template<class A3> struct Fn3 { struct B3 { virtual int call3(A3)=0; }; struct J3 : B3 { int call3(A3 a3) override { return a3.v3 + 1; } };
 int r3; template<class F3> Fn3(F3 f3) { struct L3 : B3 { int call3(A3 a3) override { return a3.v3; } }; L3 i3; J3 j3; B3 &b3 = i3, &c3 = j3; Str3 s3; s3.v3 = f3; r3 = b3.call3(s3) * 10 + c3.call3(s3); } };
int go3(){ Fn3<Str3> g3=3; return g3.r3; }
template <class T4> struct B4 { int v4; };
template <> struct B4<int>;
int g4(B4<int> *);
template <> struct B4<int> { int w4 = 7; };
template <class T4> struct B4<T4 *>; template <class T4> struct B4<T4 &>;
template <class T4> struct B4<T4 *> { int u4 = 3; };
int g4(B4<int> *q4) { return q4->w4; }
int go4() { B4<int> b4; B4<char *> c4; B4<int &> *r4 = nullptr; return g4(&b4) + c4.u4 + (r4 ? 1 : 0); }
template <class T5> struct W5 { using next5 = W5<W5<T5>>; static const int v5 = 3; T5 *t5; };
template <int N5> struct A5 { static const int v5 = A5<N5 - 1>::v5 + 1; }; template <> struct A5<0> { static const int v5 = 0; };
template <int N5> constexpr int f5() { if constexpr (N5 == 0) return 0; else return f5<N5 - 1>() + 1; }
template <int N5> int g5() { if constexpr (N5 == 0) return 0; else return g5<N5 - 1>() + 1; }
int go5() { W5<int>::next5::next5 x5; return A5<100>::v5 + f5<100>() + g5<50>() - 200 + x5.v5; }
namespace n6 { struct S6 { int v6; }; template <int N6> int ff6(S6 s6) { return s6.v6 * N6; } }
int go6() { n6::S6 s6{3}; return ff6<4>(s6); }
namespace n7 { struct S7 { int v7; }; template <class T7> int gg7(S7 s7) { return s7.v7 * sizeof(T7); } }
template <class U7> int h7(U7 u7) { return gg7<char>(u7) + gg7<int>(u7); }
int go7() { n7::S7 s7{3}; return h7(s7); }
template <class T8> int k8(T8 t8) { return kk8<2>(t8); }
namespace n8 { struct S8 { int v8; }; template <int N8> int kk8(S8 s8) { return s8.v8 + N8; } }
int go8() { n8::S8 s8{3}; return k8(s8); }
template <int N9> constexpr int f9() { return N9; }
template <int N9, int M9 = f9<N9>()> struct B9 { static const int k9 = M9; };
int go9() { return B9<4>::k9; }
template <int N10, int M10 = f10<N10>()> struct B10 { };
int go10() { return 0; }
template <class T11, int M11 = f11<T11>()> int g11(T11 t11) { return M11; }
int go11() { return 0; }
template <class T12> struct B12 { int k12 = f12<T12>(); int m12() { return f12<T12>() + 1; } };
int go12() { return 0; }
template <int N13, int M13 = (f13<N13>())> struct B13 { };
int go13() { return 0; }
template <int N14> struct A14 { }; template <int N14> struct B14 : A14<f14<N14>()> { };
int go14() { return 0; }
template <int N15> struct A15 { }; template <int N15> void g15() { A15<f15<N15>()> a15; }
int go15() { return 0; }
template <int N16, int M16 = f16<N16>(1)> struct B16 { };
int go16() { return 0; }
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
}
