extern "C" int printf(const char *, ...);
int go1() { if consteval { int x1 = zz1; } }
int go2() { auto x2 = auto{1, 2}; }
template <class T3> struct S3 { S3(T3) {} }; S3(int) -> int; int go3() { }
struct P4 { int a4; private: int b4; }; template <P4 p4> struct S4 {}; int go4() { }
template <const char *s5> struct S5 {}; int go5() { S5<"abc"> s5; }
constexpr int f6() { goto l6; l6: return 1; } int go6() { constexpr int k6 = f6(); }
int go7() { const double d7 = 1.5; constexpr double e7 = d7; }
template<int N8> struct R8{};
template<unsigned N8> int f8(R8<N8>){ return 0; }
int go8(){ return f8(R8<1>{}); }
struct N9 { N9()=default; N9(const N9&)=delete; }; int go9(){ N9 n9; auto l9=[n9]{}; }
int g10(); struct S10 { int a10; }; int go10() { auto x10 = auto{1, 2}; auto y10 = auto(1, 2); auto z10 = auto{}; auto w10 = auto(); auto u10 = auto{3}; auto v10 = auto(g10()); auto t10 = auto{S10{1}}; return u10; }
constexpr int f11() { goto l11; l11: return 1; } constexpr int h11(int k11) { if (k11) goto e11; return 2; e11: return 3; } int go11() { constexpr int k11 = f11(); constexpr int a11 = h11(0); constexpr int b11 = h11(1); static int c11 = f11(); return c11; }
template <int N12> struct R12 { }; template <unsigned N12> int f12(R12<N12>) { return 0; } template <long N12> int g12(R12<N12> *) { return 0; } template <auto N12> int h12(R12<N12>) { return N12; } template <int N12> int i12(R12<N12>) { return N12; } template <class T12, unsigned K12> int j12(T12 (&)[K12]) { return K12; }
int go12() { f12(R12<1>{}); R12<2> r12;
  g12(&r12); int a12[3]; return h12(r12) + i12(r12) + j12(a12); }
constexpr int f13() {
  goto l13;
l13:
  return 1;
}
int go13() {
  constexpr int k13 = f13();
  return k13;
}
constexpr int h14(int k14) {
  if (k14) goto e14;
  return 2;
e14:
  return 3;
}
constexpr int a14 = h14(0);
constexpr int b14 = h14(1);
static_assert(h14(0) == 2);
static_assert(h14(1) == 3);
int go14() { static int c14 = h14(1); return c14 + a14; }
constexpr int s15(int n15) {
  int t15 = 0;
again15:
  if (n15 > 0) { t15 += n15; n15--; goto again15; }
  return t15;
}
int go15() { int q15 = s15(4); return q15 + s15(0) - 10; }
constexpr int s16(int n16) { int t16 = 0;
  for (int i16 = 0; i16 < n16; i16++) { if (i16 == 2) goto out16; t16 += i16; }
out16:
  return t16; }
int go16() { constexpr int z16 = s16(1);
  constexpr int y16 = s16(3); return z16 + y16; }
int main() { return 0; }
