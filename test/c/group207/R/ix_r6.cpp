#include <cstddef>
extern "C" int printf(const char *, ...);
extern "C" int puts(const char *);
namespace a1 { template <char... cs1> constexpr int operator""_m1() { return sizeof...(cs1); } int goo1() { return 345_m1 - 3; } } namespace b1 { template <char... cs1> constexpr int operator""_m1() { return 10 + sizeof...(cs1); } int goo1() { return 345_m1 - 13; } }
int go1() { using namespace a1; return 12_m1 - 2 + a1::goo1() + b1::goo1(); }
namespace a2 { constexpr int operator""_m2(unsigned long long v2) { return v2; } int goo2() { return 345_m2 - 345; } } namespace b2 { constexpr int operator""_m2(unsigned long long v2) { return 10 + v2; } int goo2() { return 345_m2 - 355; } }
int go2() { using namespace a2; return 12_m2 - 12 + a2::goo2() + b2::goo2(); }
template <int N3> struct F3 { char d3[N3]{}; constexpr F3(const char (&s3)[N3]) { for (int i3 = 0; i3 < N3; ++i3) d3[i3] = s3[i3]; } };
namespace a3 { template <F3 S3> constexpr int operator""_m3() { return sizeof(S3.d3); } int goo3() { return "abc"_m3 - 4; } } namespace b3 { template <F3 S3> constexpr int operator""_m3() { return 10 + sizeof(S3.d3); } int goo3() { return "abc"_m3 - 14; } }
int go3() { using namespace a3; return "x"_m3 - 2 + a3::goo3() + b3::goo3(); }
namespace a4 { template <int N4> struct F4 { char d4[N4]{}; constexpr F4(const char (&s4)[N4]) { for (int i4 = 0; i4 < N4; ++i4) d4[i4] = s4[i4]; } }; template <F4 S4> constexpr int operator""_m4() { return sizeof(S4.d4); } int goo4() { return "abc"_m4 - 4; } } 
namespace b4 { template <int N4> struct F4 { char d4[N4]{}; constexpr F4(const char (&s4)[N4]) { for (int i4 = 0; i4 < N4; ++i4) d4[i4] = s4[i4]; } }; template <F4 S4> constexpr int operator""_m4() { return 10 + sizeof(S4.d4); } int goo4() { return "abc"_m4 - 14; } }
int go4() { using namespace a4; return "x"_m4 - 2 + a4::goo4() + b4::goo4(); }
namespace a5 { inline namespace literals5 { constexpr int operator""_s5(const char *p5, std::size_t n5) { return n5; } } int goo5() { return "abc"_s5 - 3; } } namespace b5 { namespace literals5 { constexpr int operator""_s5(const char *p5, std::size_t n5) { return 10 + n5; } } int goo5() { using namespace literals5; return "abc"_s5 - 13; } }
int go5() { using namespace b5::literals5; return "x"_s5 - 11 + a5::goo5() + b5::goo5(); }
namespace b6 { namespace literals6 { constexpr int operator""_s6(const char *p6, std::size_t n6) { return 10 + n6; } } int goo6() { using namespace literals6; return "abc"_s6 - 13; } } namespace a6 { constexpr int operator""_s6(const char *p6, std::size_t n6) { return n6; } }
int go6() { return b6::goo6(); }
namespace a7 { inline namespace literals7 { constexpr int operator""_s7(const char *p7, std::size_t n7) { return n7; } } int goo7() { return "abc"_s7 - 3; } } namespace b7 { constexpr int operator""_s7(const char *p7, std::size_t n7) { return 10 + n7; } }
int go7() { return a7::goo7(); }
namespace a8 { constexpr int operator""_s8(const char *p8, std::size_t n8) { return n8; } } namespace b8 { namespace literals8 { constexpr int operator""_s8(const char *p8, std::size_t n8) { return 10 + n8; } } }
int go8() { using namespace b8::literals8; return "x"_s8 - 11; }
namespace a9 { constexpr int operator""_s9(const char *p9, std::size_t n9) { return n9; } constexpr int operator""_s9(unsigned long long n9) { return n9 + 1; } } namespace b9 { namespace literals9 { constexpr int operator""_s9(const char *p9, std::size_t n9) { return 10 + n9; } constexpr int operator""_s9(long double n9) { return 20 + n9; } } }
int k9() { using a9::operator""_s9; return "x"_s9 - 1 + 3_s9 - 4; } int j9() { { using namespace a9; if ("xy"_s9 != 2) return 5; } using namespace b9::literals9; return "x"_s9 - 11 + 1.5_s9 - 21; } int i9() { using namespace a9; using namespace b9::literals9; return 2_s9 - 3 + 2.5_s9 - 22 + b9::literals9::operator""_s9("abc", 3) - 13 + a9::operator""_s9(5) - 6; }
int go9() { return k9() + j9() + i9(); }
extern "C" int puts(const char *);
namespace a10 { template <char... c10> constexpr int operator""_m10() { puts(__PRETTY_FUNCTION__); return sizeof...(c10); } int operator""_k10(unsigned long long v10) { puts(__PRETTY_FUNCTION__); return v10; } } namespace b10 { int operator""_k10(unsigned long long v10) { puts(__PRETTY_FUNCTION__); return v10; } int operator""_k10(char v10) { puts(__func__); return v10; } int operator""_k10(const char *p10, decltype(sizeof 0) n10) { return n10; }
struct S10 { int v10 = 4_k10; int f10(int x10 = 5_k10) { return x10 + "ab"_k10; } }; template <class T10> T10 tf10() { return T10(7_k10); } constexpr int arr10 = 3; }
namespace a10 { int z10 = 6_k10; struct T10 { int w10 = 8_k10; }; } int go10() { b10::S10 s10; a10::T10 t10; int (*p10)(unsigned long long) = a10::operator""_k10; return s10.v10 - 4 + s10.f10() - 7 + b10::tf10<int>() - 7 + a10::z10 - 6 + t10.w10 - 8 + p10(3) - 3 + a10::operator""_m10<'1', '2'>() - 2 + a10::operator""_k10(9) - 9; }
namespace a11 { int operator""_k11(unsigned long long v11) { return v11; } } int go11() { int (*p11)(unsigned long long) = a11::operator""_k11; return p11(3) - 3; }
namespace a12 { template <char... c12> constexpr int operator""_m12() { return sizeof...(c12); } } int go12() { return a12::operator""_m12<'1', '2'>() - 2; }
namespace a13 { int operator""_k13(unsigned long long v13) { return v13; } } int go13() { return a13::operator""_k13(9) - 9; }
template <char... c14> constexpr int operator""_m14() { return sizeof...(c14); } int go14() { return operator""_m14<'1', '2'>() - 2; }
int operator""_k15(const char *p15) { return p15[0]; } int operator""_q15(char c15) { return c15; } int go15() { return 3_k15 - '3' + 'a'_q15 - 'a'; }
namespace a16 { template <char... c16> constexpr int operator""_m16() { return sizeof...(c16); } struct S16 { int v16; }; template <class T16> int operator+(S16 s16, T16 t16) { return s16.v16 + t16; } template <class T16> int operator<(S16 s16, T16 t16) { return s16.v16 < t16; } } int go16() { a16::S16 s16{3}; return a16::operator""_m16<'1', '2'>() - 2 + a16::operator+<int>(s16, 2) - 5 + a16::operator+(s16, 2) - 5 + a16::operator< <int>(s16, 2) + a16::operator<(s16, 2); }
struct S17 { int v17; template <class T17> T17 operator()(T17 t17) const { return v17 + t17; } template <class T17> T17 operator+(T17 t17) const { return v17 + t17; } }; struct D17 : S17 { int goo17() { return S17::operator()<int>(2) + S17::operator+<long>(3) + this->S17::operator()<int>(1); } }; int go17() { D17 d17{{1}}; return d17.goo17() - 9 + d17.operator()<int>(1) - 2 + d17.S17::operator()<int>(1) - 2; }
namespace a18 { struct S18 { int v18; }; template <class T18> int operator+(S18 s18, T18 t18) { return s18.v18 + t18; } } int go18() { a18::S18 s18{3}; return a18::operator+<int>(s18, 2) - 5; }
namespace a19 { struct S19 { int v19; }; template <class T19> int operator<(S19 s19, T19 t19) { return s19.v19 < t19; } } int go19() { a19::S19 s19{3}; return a19::operator< <int>(s19, 2) + a19::operator<(s19, 2); }
struct S20 { int v20; template <class T20> T20 operator()(T20 t20) const { return v20 + t20; } }; struct D20 : S20 { int goo20() { return S20::operator()<int>(2); } }; int go20() { D20 d20{{1}}; return d20.goo20() - 3; }
struct S21 { int v21; template <class T21> T21 operator+(T21 t21) const { return v21 + t21; } }; struct D21 : S21 { int goo21() { return S21::operator+<long>(3); } }; int go21() { D21 d21{{1}}; return d21.goo21() - 4; }
struct S22 { int v22; template <class T22> T22 operator()(T22 t22) const { return v22 + t22; } }; struct D22 : S22 { int goo22() { return this->S22::operator()<int>(1); } }; int go22() { D22 d22{{1}}; return d22.goo22() - 2; }
struct S23 { int v23; template <class T23> T23 operator()(T23 t23) const { return v23 + t23; } }; struct D23 : S23 { }; int go23() { D23 d23{{1}}; return d23.operator()<int>(1) - 2 + d23.S23::operator()<int>(1) - 2; }
struct S24 { int v24; template <class T24> T24 operator()(T24 t24) const { return v24 + t24; } }; struct D24 : S24 { int goo24() { return S24::template operator()<int>(2) + operator()<int>(4) + operator()(5); } }; int go24() { D24 d24{{1}}; return d24.goo24() - 14; }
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
}
