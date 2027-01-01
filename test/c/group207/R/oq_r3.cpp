extern "C" int printf(const char *, ...);
struct Q1 { int f1() noexcept { return 5; } int g1() const { return 6; } int h1() { return 7; } int k1() const noexcept { return 8; } int r1() & { return 9; } }; struct R1 : Q1 { };
int pm1(int (Q1::*)()) { return 1; } int pm1(int (Q1::*)() const) { return 2; } int pn1(int (R1::*)()) { return 3; } int pq1(int (Q1::*)() const) { return 4; } template <class T1, class C1> int pt1(T1 (C1::*)()) { return 5; } template <class T1, class C1> int pt1(T1 (C1::*)() const) { return 6; } int pr1(int (Q1::*)() &) { return 7; } int pr1(...) { return 8; }
int go1() { printf("%d %d %d %d ", pm1(&Q1::f1), pm1(&Q1::g1), pm1(&Q1::h1), pm1(&Q1::k1)); printf("%d %d %d ", pn1(&Q1::f1), pn1(&Q1::h1), pq1(&Q1::k1)); printf("%d %d %d %d ", pt1(&Q1::f1), pt1(&Q1::g1), pt1(&Q1::h1), pt1(&Q1::k1)); printf("%d %d\n", pr1(&Q1::r1), pr1(&Q1::h1)); return 0; }
namespace m2 { struct M2 { int v2; }; enum E2 { e0_2, e1_2 }; }
namespace n2 { int operator+(m2::M2 a2, int b2) { return a2.v2 + b2 + 100; } int operator-(m2::E2 a2, int b2) { return 50 + b2; } template <class T2> int operator*(const T2 &a2, m2::M2 b2) { return 70 + b2.v2; }
  template <class T2> int f2(T2 a2) { return a2 + 1; } int g2(m2::M2 a2) { return a2 + 1; } struct K2 { template <class T2> int h2(T2 a2) { return a2 + 1; } int k2(m2::M2 a2) { return a2 + 1; } static int s2(m2::M2 a2) { return a2 + 2; } }; template <class T2> struct Q2 { int q2(T2 a2) { return a2 + 1; } }; int l2(m2::M2 a2) { auto x2 = [](auto b2) { return b2 + 1; }; return x2(a2); } int w2(m2::E2 e2) { return e2 - 1; } template <class T2> int u2(T2 e2) { return e2 - 2; } int y2(m2::M2 a2) { return 3 * a2; } namespace o2 { int z2(m2::M2 a2) { return a2 + 5; } template <class T2> int zz2(T2 a2) { return 2 * a2; } } }
int go2() { m2::M2 a2{1}; printf("%d %d %d %d %d %d %d %d %d %d %d %d\n", n2::f2(a2), n2::g2(a2), n2::K2().h2(a2), n2::K2().k2(a2), n2::K2::s2(a2), n2::Q2<m2::M2>().q2(a2), n2::l2(a2), n2::w2(m2::e1_2), n2::u2(m2::e1_2), n2::y2(a2), n2::o2::z2(a2), n2::o2::zz2(a2)); { using namespace n2; printf("%d %d ", a2 + 1, 2 * a2); } { using n2::operator+; printf("%d\n", a2 + 2); } return 0; }
namespace a3 { struct S3 { S3(int) { } S3() { } }; template <class T3> int operator,(const T3 &, S3) { return 2; } int operator&(const S3 &, int) { return 3; } int operator&(const S3 &, bool) { return 4; } int operator^(S3, S3) { return 5; } }
namespace b3 { struct S3 { int v3; operator int() const { return v3; } }; int r3(S3 s3, long l3) { auto x3 = (s3, l3); return sizeof x3 == 8; } int t3(S3 s3) { return (s3 & 1) + (true & s3) * 10 + (s3 ^ s3); } }
int go3() { b3::S3 s3{3}; printf("%d %d\n", b3::r3(s3, 4), b3::t3(s3)); return 0; }
namespace a4 { inline namespace v1_4 { struct S4 { int v4; }; int operator+(S4 a4, S4 b4) { return a4.v4 + b4.v4; } } namespace d4 { struct D4 : S4 { }; template <class T4> struct W4 { T4 t4; }; int operator-(W4<S4>, int) { return 9; } } template <class T4> int operator-(T4, S4) { return 6; } }
int go4() { a4::d4::D4 x4{{1}}; a4::S4 y4{2}; a4::d4::W4<a4::S4> w4{y4}; printf("%d %d %d %d\n", x4 + y4, w4 - 1, 1 - y4, w4 - y4); return 0; }
namespace n5 { enum E5 { e0_5, e1_5 }; enum class F5 { f0_5 }; int operator+(E5, int) { return 7; } int operator+(F5, F5) { return 8; } template <class T5> int operator-(F5, T5) { return 9; } struct S5 { }; namespace i5 { int operator+(S5, int) { return 1; } } int operator+(S5, long) { return 2; } struct T5 { friend int operator+(T5, int) { return 3; } friend int operator*(int, T5) { return 4; } }; template <class X5> struct U5 { friend int operator+(U5, int) { return 5; } friend int operator+(int, U5) { return 6; } }; }
int go5() { n5::S5 s5; n5::T5 t5; n5::U5<int> u5; printf("%d %d %d %d %d %d %d %d\n", n5::e1_5 + 1, n5::F5::f0_5 + n5::F5::f0_5, n5::F5::f0_5 - 1, s5 + 1, t5 + 1, 2 * t5, u5 + 1, 1 + u5); { using namespace n5::i5; printf("%d ", s5 + 1); } { using n5::i5::operator+; printf("%d\n", s5 + 1); } return 0; }
template <class T6> struct V6 { T6 e6; template <bool C6> class S6; S6<true> end() const { return S6<true>(e6); } };
template <class T6> template <bool C6> class V6<T6>::S6 { T6 end_6 = 0; public: S6(T6 e6) : end_6(e6) {} friend bool operator==(const T6 &x6, const S6 &y6) { return x6 == y6.end_6; } };
int go6() { V6<int> v6{5}; int i6 = 5; return i6 == v6.end() ? 0 : 1; }
template <class T7> struct V7 { T7 e7; template <bool C7> class S7 { T7 end_7 = 0; public: S7(T7 e7) : end_7(e7) {} friend bool operator==(const T7 &x7, const S7 &y7) { return x7 == y7.end_7; } }; S7<true> end() const { return S7<true>(e7); } };
int go7() { V7<int> v7{5}; int i7 = 5; return i7 == v7.end() ? 0 : 1; }
template <bool C8> class S8 { int end_8 = 0; public: S8(int e8) : end_8(e8) {} friend bool operator==(const int &x8, const S8 &y8) { return x8 == y8.end_8; } };
int go8() { S8<true> s8(5); int i8 = 5; return i8 == s8 ? 0 : 1; }
template <class T9> struct V9 { T9 e9; template <bool C9> class S9; S9<true> end() const { return S9<true>(e9); } };
template <class T9> template <bool C9> class V9<T9>::S9 { T9 end_9 = 0; friend class S9<!C9>; public: S9(T9 e9) : end_9(e9) {} friend bool operator==(const T9 &x9, const S9 &y9) { return x9 == y9.end_9; } };
int go9() { V9<int> v9{5}; int i9 = 5; return i9 == v9.end() ? 0 : 1; }
template <class T10> struct V10 { T10 e10; template <bool C10> class S10; S10<true> end() const { return S10<true>(e10); } };
template <class T10> template <bool C10> class V10<T10>::S10 { T10 end_10 = 0; public: S10(T10 e10) : end_10(e10) {} S10(S10<!C10> s10) requires C10 : end_10(7) { } friend bool operator==(const T10 &x10, const S10 &y10) { return x10 == y10.end_10; } };
int go10() { V10<int> v10{5}; int i10 = 5; return i10 == v10.end() ? 0 : 1; }
template <class T11> struct V11 { T11 e11; template <bool C11> class S11; S11<true> end() const { return S11<true>(e11); } };
template <class T11> template <bool C11> class V11<T11>::S11 { T11 end_11 = 0; public: S11(T11 e11) : end_11(e11) {} S11(S11<!C11> s11) requires C11 : end_11(7) { } };
int go11() { V11<int> v11{5}; v11.end(); return 0; }
template <class T12> struct V12 { T12 e12; template <bool C12> class S12; S12<true> end() const { return S12<true>(e12); } };
template <class T12> template <bool C12> class V12<T12>::S12 { T12 end_12 = 0; public: S12(T12 e12) : end_12(e12) {} friend bool operator==(const T12 &x12, const S12 &y12) { return x12 == y12.end_12; } };
int go12() { V12<int> v12{5}; int i12 = 5; if (i12 == v12.end()) return i12 == v12.end() ? 0 : 1; return 2; }
struct U13 { int v13; U13(int i13) : v13(i13) { } friend int operator*(U13, int) { return 1; } friend int operator-(const U13 &) { return 2; } friend int operator*(const U13 &, const U13 &) { return 3; } }; struct A13 { operator U13() const { return U13(1); } operator int() const { return 7; } };
struct W13 { friend int operator+(W13, A13) { return 5; } };
template <class X13, class Y13> constexpr bool ml13 = requires(X13 x13, Y13 y13) { x13 * y13; }; template <class X13, class Y13> constexpr bool pl13 = requires(X13 x13, Y13 y13) { x13 + y13; };
int go13() { A13 a13; U13 u13(1); W13 w13; printf("%d %d %d %d %d %d\n", a13 * 2, -a13, u13 * 2, -u13, w13 + a13, a13 * a13); printf("%d%d%d%d\n", ml13<A13, int>, pl13<W13, W13>, pl13<A13, W13>, ml13<W13, W13>); return 0; }
struct A14 { int operator()(short &&) & { return 7; } int operator()(int) const & { return 8; } }; struct B14 : A14 { };
int go14() { int i14 = 1; return static_cast<B14 &&>(B14{})(1) - 8; }
struct A15 { int operator()(short &&) & { return 7; } int operator()(int) const & { return 8; } }; struct B15 : A15 { };
int go15() { return B15{}(1) - 8 + A15{}(1) - 8 + static_cast<A15 &&>(A15{})(1) - 8; }
struct A16 { int f16(short &&) & { return 7; } int f16(int) const & { return 8; } }; struct B16 : A16 { };
int go16() { B16 b16; return B16{}.f16(1) - 8 + static_cast<B16 &&>(b16).f16(1) - 8; }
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
