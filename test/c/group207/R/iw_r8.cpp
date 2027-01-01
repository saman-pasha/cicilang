extern "C" int printf(const char *, ...);
template <class T1> T1 &&dv1(); template <class T1, class = void> struct inv1 { enum { value = 0 }; }; template <class T1> struct inv1<T1, decltype(void(dv1<T1>()()))> { enum { value = 1 }; };
template <class F1> auto curry1(F1 f1) { if constexpr (inv1<F1>::value) return f1(); else return [f1](auto x1) { return curry1([f1, x1](auto... r1) -> decltype(f1(x1, r1...)) { return f1(x1, r1...); }); }; }
int go1() { return curry1([](int a1) { return a1 + 1; })(4) - 5; return 0; }
template <class T2> T2 &&dv2(); template <class T2, class = void> struct inv2 { enum { value = 0 }; }; template <class T2> struct inv2<T2, decltype(void(dv2<T2>()()))> { enum { value = 1 }; };
template <class F2> auto curry2(F2 f2) { if constexpr (inv2<F2>::value) return f2(); else return [g2 = f2](auto x2) { return curry2([h2 = g2, y2 = x2](auto... r2) -> decltype(h2(y2, r2...)) { return h2(y2, r2...); }); }; }
int go2() { return curry2([](int a2) { return a2 + 1; })(4) - 5; return 0; }
template <class T3> T3 &&dv3(); template <class T3, class = void> struct inv3 { enum { value = 0 }; }; template <class T3> struct inv3<T3, decltype(void(dv3<T3>()()))> { enum { value = 1 }; };
template <class F3> int cu3(F3 f3) { if constexpr (inv3<F3>::value) return f3(); else return 7; }
int go3() { auto f3 = [](int a3) { return a3 + 1; }; int x3 = 4; return cu3([f3, x3](auto... r3) -> decltype(f3(x3, r3...)) { return f3(x3, r3...); }) - 5; return 0; }
struct N4 { }; int v4 = 3; template <class T4> auto f4(T4 t4) -> decltype(v4 + t4) { return v4 + t4; } struct S4 { int w4 = 2; template <class T4> auto g4(T4 t4) -> decltype(w4 + t4) { return w4 + t4; } };
int go4() { N4 v4, w4; S4 s4; return f4(1) + s4.g4(1) - 7; }
int go5() { int k5 = 3; static int z5 = 2; auto l5 = [](auto a5) -> decltype(a5 + k5 + z5) { return a5; }; auto m5 = [&](auto a5) -> decltype(a5 + k5) { return a5 + k5; }; return l5(4) + m5(1) - 8; }
int go6() { int k6 = 3; static int z6 = 2; auto l6 = [](auto a6) -> decltype(a6 + k6 + z6) { return a6; }; auto m6 = [&](auto a6) -> decltype(a6 + k6) { return a6 + k6; }; return l6(4) + m6(1) - 8; }
int go7() { int k7 = 3; auto l7 = [](auto a7) -> decltype(a7 + k7) { return a7; }; return l7(4) - 4; }
int go8() { static int z8 = 2; auto l8 = [](auto a8) -> decltype(a8 + z8) { return a8; }; return l8(4) - 4; }
int go9() { int k9 = 3; auto m9 = [&](auto a9) -> decltype(a9 + k9) { return a9 + k9; }; return m9(1) - 4; }
int dim10(int a10) { return a10; }
struct D10 { int d_10; D10(int d10) { if (d10 < 1 || d10 > dim10(3)) d_10 = 9; } };
int go10() { return D10(4).d_10 == 9 ? 0 : 1; }
int dim11(int a11) { return a11; }
struct D11 { int d_11 = 0; void f11(int d11) { if (d11 < 1 || d11 > dim11(3)) d_11 = 9; } };
int go11() { D11 d11; d11.f11(4); return d11.d_11 == 9 ? 0 : 1; }
int dim12(int a12) { return a12; }
int f12(int d12) { if (d12 < 1 || d12 > dim12(3)) return 9; return 1; }
int go12() { return f12(4) == 9 ? 0 : 1; }
int dim13(int a13) { return a13; }
struct D13 { int d_13 = 0; void f13(int d13) { while (d13 < 1 || d13 > dim13(3)) { d_13 = 9; break; } for (; d13 < 1 || d13 > dim13(3);) { d_13++; break; } switch (d13 < 1 || d13 > dim13(3)) { case true: d_13++; } } };
int go13() { D13 d13; d13.f13(4); return d13.d_13 == 11 ? 0 : 1; }
int dim14(int a14) { return a14; }
struct D14 { int d_14 = 0; void f14(int d14) { int i14 = 2; if (i14 < 1 || i14 > dim14(1)) d_14 = 9; } };
int go14() { D14 d14; d14.f14(4); return d14.d_14 == 9 ? 0 : 1; }
int dim15(int a15) { return a15; }
struct D15 { int d_15 = 0; D15(int d15); void f15(int d15); }; D15::D15(int d15) { if (d15 < 1 || d15 > dim15(3)) d_15 = 9; } void D15::f15(int d15) { if (d15 < 1 || d15 > dim15(3)) d_15++; }
int go15() { D15 d15(4); d15.f15(4); return d15.d_15 == 10 ? 0 : 1; }
int dim16(int a16) { return a16; }
struct D16 { int d_16 = 2; int f16() { if (d_16 < 1 || d_16 > dim16(1)) return 9; return 0; } int e16 = 3; int g16() { if (e16 < 1 || e16 > dim16(1)) return 9; return 0; } int h16() { if (z16 < 1 || z16 > dim16(1)) return 9; return 0; } int z16 = 5; };
int go16() { D16 d16; return d16.f16() + d16.g16() + d16.h16() == 27 ? 0 : 1; }
int go17() { int x17 = 5, lo17 = 1, hi17 = 4; bool bad17(x17 < lo17 || x17 > hi17); bool good17{x17 < lo17 || x17 > hi17}; return bad17 + good17 - 2; }
struct V18 { int a18, b18; bool operator<(const V18 &o18) const { return a18 < o18.a18 || (a18 == o18.a18 && b18 < o18.b18); } bool operator>(const V18 &o18) const { return o18 < *this; } };
int go18() { V18 v18{3, 0}; if (v18 < V18{1, 0} || v18 > V18{2, 0}) return 0; return 1; }
int g19 = 4; int f19(int a19) { return a19; } int go19() { if (g19 < 1 || g19 > f19(3)) { while (g19 < 9 && g19 > f19(3)) g19++; return g19 - 9; } return 1; }
namespace a20 { namespace { int n20 = 0; int touch20() { return ++n20; } } inline namespace f20 { int ver20() { return touch20(); } } }
int go20() { return a20::ver20() == 1 ? 0 : 1; }
namespace a21 { namespace { int n21 = 0; int touch21() { return ++n21; } } namespace f21 { int ver21() { return touch21() + n21; } } }
int go21() { return a21::f21::ver21() == 2 ? 0 : 1; }
namespace a22 { int n22 = 0; int touch22() { return ++n22; } inline namespace f22 { int ver22() { return touch22(); } } }
int go22() { return a22::ver22() == 1 ? 0 : 1; }
namespace { int n23 = 0; int touch23() { return ++n23; } struct S23 { int k23 = 2; }; } inline namespace f23 { int ver23() { S23 s23; return touch23() + s23.k23; } }
int go23() { return ver23() == 3 ? 0 : 1; }
namespace a24 { namespace { struct S24 { int k24 = 2; }; enum E24 { X24, Y24 }; constexpr int q24 = 4; template <class T24> T24 tw24(T24 t24) { return t24 + t24; } } namespace f24 { struct G24 { S24 s24; E24 e24 = Y24; }; int ver24() { G24 g24; S24 t24; return g24.s24.k24 + t24.k24 + g24.e24 + q24 + tw24(1); } } }
int go24() { return a24::f24::ver24() == 11 ? 0 : 1; }
namespace a25 { inline namespace v1_25 { int touch25() { return 3; } struct S25 { int k25 = 2; }; } namespace f25 { int ver25() { S25 s25; return touch25() + s25.k25; } } }
int go25() { return a25::f25::ver25() == 5 ? 0 : 1; }
namespace { int f26(int) { return 2; } int g26() { return 5; } } inline namespace v1_26 { namespace { int f2_26(int) { return 12; } } int goo26() { return f2_26(1) + g26(); } } namespace w26 { inline namespace v2_26 { int f26(int) { return 7; } int goo26() { return f26(1) + g26(); } } }
int go26() { return goo26() - 17 + w26::goo26() - 12; }
struct Shape27 { enum class Kind27 { A27, B27 }; typedef int T27; using U27 = long; struct In27 { int k27 = 4; }; };
template <class D27, class B27 = Shape27> struct Cloner27 : B27 { };
struct Circle27 : Cloner27<Circle27> { Kind27 kind27() const { return Kind27::B27; } T27 t27 = 3; U27 u27 = 4; In27 in27; };
int go27() { return Circle27{}.kind27() == Shape27::Kind27::B27 ? Circle27{}.t27 - 3 + Circle27{}.u27 - 4 + Circle27{}.in27.k27 - 4 : 1; }
struct Shape28 { enum class Kind28 { A28, B28 }; typedef int T28; };
template <class B28> struct Mix28 : B28 { int m28 = 1; }; template <class B28> struct Mid28 : Mix28<B28> { };
struct Circle28 : Mid28<Shape28> { Kind28 k28 = Kind28::B28; T28 t28 = 3; Kind28 get() { T28 x28 = 1; return k28; } };
int go28() { Circle28 c28; return c28.get() == Shape28::Kind28::B28 ? c28.t28 - 3 : 1; }
template <class T29, int R29> struct Mat29 { T29 a29[R29]{};
  template <int K29> friend Mat29<T29, K29> operator*(const Mat29& x29, const Mat29<T29, K29>& y29) { return y29; } };
int go29() { Mat29<int, 2> a29{{2, 3}}; auto b29 = a29 * a29; return b29.a29[1] == 3 ? 0 : 1; }
template <class T30, int R30, int C30> struct Mat30 { T30 a30[R30][C30]{};
  template <int K30> Mat30<T30, R30, K30> operator*(const Mat30<T30, C30, K30>& y30) const { Mat30<T30, R30, K30> r30; for (int i30 = 0; i30 < R30; ++i30) for (int j30 = 0; j30 < K30; ++j30) for (int k30 = 0; k30 < C30; ++k30) r30.a30[i30][j30] += a30[i30][k30] * y30.a30[k30][j30]; return r30; } };
int go30() { Mat30<int, 2, 3> a30{{{1, 2, 3}, {4, 5, 6}}}; Mat30<int, 3, 2> b30{{{1, 0}, {0, 1}, {1, 1}}}; auto c30 = a30 * b30; return c30.a30[0][0] == 4 && c30.a30[1][1] == 11 ? 0 : 1; }
template <class T31, int R31> struct Mat31 { T31 a31[R31]{}; template <int K31> friend int cnt31(const Mat31& x31, const Mat31<T31, K31>& y31) { return R31 * 10 + K31; } template <class U31> friend U31 sum31(const Mat31 &m31, U31 z31) { for (auto v31 : m31.a31) z31 += v31; return z31; } };
int go31() { Mat31<int, 2> a31{{2, 3}}; Mat31<int, 3> b31{{1, 2, 3}}; return cnt31(a31, b31) - 23 + cnt31(b31, a31) - 32 + (int)sum31(a31, 1.5) - 6; }
template <int R32> struct V32 { int a32[R32]{}; template <int K32> friend V32<R32 + K32> cat32(const V32 &x32, const V32<K32> &y32) { V32<R32 + K32> r32; for (int i32 = 0; i32 < R32; i32++) r32.a32[i32] = x32.a32[i32]; for (int i32 = 0; i32 < K32; i32++) r32.a32[R32 + i32] = y32.a32[i32]; return r32; }
  template <int K32> friend V32<K32> cut32(const V32 &x32, V32<K32> y32) { for (int i32 = 0; i32 < K32; i32++) y32.a32[i32] = x32.a32[i32]; return y32; } };
int go32() { V32<2> a32{{2, 3}}; V32<3> b32{{1, 2, 3}}; auto c32 = cat32(a32, b32); auto d32 = cut32(c32, V32<4>{}); return sizeof(c32) / 4 - 5 + c32.a32[4] - 3 + d32.a32[2] - 1 + sizeof(d32) / 4 - 4; }
struct W33 { int a33, b33; }; template <class T33> struct Q33 { T33 *p33; static_assert(sizeof(T33) == 4, "asked"); int n33; Q33(T33 x33, T33 y33) : p33(nullptr), n33(x33 + y33) {} };
template <class T33> struct A33 { static int f33(const Q33<T33> &v33) { return v33.n33; } };
int go33() { return A33<int>::f33({1, 2}) - 3; }
struct W34 { int a34, b34; }; template <class T34> struct Q34 { T34 *p34; static_assert(sizeof(T34) == 4, "asked"); int n34; Q34(T34 x34, T34 y34) : p34(nullptr), n34(x34 + y34) {} };
template <class T34> struct A34 { static int f34(Q34<T34> v34) { return v34.n34; } int g34(Q34<T34> v34) { return v34.n34; } };
int go34() { return A34<int>::f34({1, 2}) - 3 + A34<int>().g34({1, 2}) - 3; }
struct P35 { int a35 = 3; template <int I35> auto &get() const & { return a35; } template <int I35> auto &get() & { return a35; } }; int go35() { P35 p35; p35.get<0>()++; const P35 &c35 = p35; return c35.get<0>() + p35.a35 - 8; }
struct P36 { int a36 = 3; template <int I36> const int &get() const & { return a36; } template <int I36> int &get() & { return a36; } }; int go36() { P36 p36; p36.get<0>()++; const P36 &c36 = p36; return c36.get<0>() + p36.a36 - 8; }
struct P37 { int a37 = 3; template <int I37> auto &get() const { return a37; } template <int I37> auto &get() { return a37; } }; int go37() { P37 p37; p37.get<0>()++; const P37 &c37 = p37; return c37.get<0>() + p37.a37 - 8; }
struct P38 { int a38 = 3; template <class T38> auto &get(T38) const & { return a38; } template <class T38> auto &get(T38) & { return a38; } }; int go38() { P38 p38; p38.get(0)++; const P38 &c38 = p38; return c38.get(0) + p38.a38 - 8; }
struct P39 { int a39 = 3; auto &get() const & { return a39; } auto &get() & { return a39; } }; int go39() { P39 p39; p39.get()++; const P39 &c39 = p39; return c39.get() + p39.a39 - 8; }
struct P40 { int a40 = 3; template <int I40> decltype(auto) get() const & { return (a40); } template <int I40> decltype(auto) get() & { return (a40); } }; int go40() { P40 p40; p40.get<0>()++; const P40 &c40 = p40; return c40.get<0>() + p40.a40 - 8; }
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
  printf(" = %d\n", go27());
  printf(" = %d\n", go28());
  printf(" = %d\n", go29());
  printf(" = %d\n", go30());
  printf(" = %d\n", go31());
  printf(" = %d\n", go32());
  printf(" = %d\n", go33());
  printf(" = %d\n", go34());
  printf(" = %d\n", go35());
  printf(" = %d\n", go36());
  printf(" = %d\n", go37());
  printf(" = %d\n", go38());
  printf(" = %d\n", go39());
  printf(" = %d\n", go40());
}
