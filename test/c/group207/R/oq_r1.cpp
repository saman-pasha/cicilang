#include <compare>
#include <utility>
extern "C" int printf(const char *, ...);
struct A1 { int v1; bool operator==(const A1 &o1) const { return v1 == o1.v1; } auto operator<=>(const A1 &o1) const { return v1 <=> o1.v1; } }; struct B1 { int v1; operator A1() const { return A1{v1}; } };
int go1() { A1 a1{1}, b1{2}; B1 c1{1}; printf("%d%d%d%d%d%d %d%d%d%d\n", a1 == b1, a1 != b1, a1 < b1, a1 > b1, a1 <= b1, a1 >= b1, a1 == c1, c1 == a1, c1 < b1, c1 != b1); printf("%d\n", (a1 <=> b1) < 0); return 0; }
struct A2 { int v2; }; struct B2 { int v2; }; bool operator==(const A2 &a2, const B2 &b2) { return a2.v2 == b2.v2; } std::strong_ordering operator<=>(const A2 &a2, const B2 &b2) { return a2.v2 <=> b2.v2; }
int go2() { A2 a2{1}; B2 b2{2}; printf("%d%d%d%d%d%d%d%d\n", a2 == b2, b2 == a2, a2 != b2, b2 != a2, a2 < b2, b2 < a2, a2 >= b2, b2 >= a2); printf("%d %d\n", (a2 <=> b2) < 0, (b2 <=> a2) < 0); return 0; }
enum E3 { e0_3, e1_3 }; enum class F3 { f0_3, f1_3 }; struct C3 { operator E3() const { return e1_3; } }; struct D3 { operator F3() const { return F3::f1_3; } }; struct P3 { int *p3; operator int *() const { return p3; } };
int go3() { int i3, j3; P3 p3{&i3}, q3{&j3}; C3 c3; D3 d3; printf("%d %d %d %d %d %d %d\n", c3 == e1_3, c3 == e0_3, d3 == F3::f1_3, F3::f0_3 < d3, p3 == &i3, p3 == q3, p3 != nullptr); printf("%d %d\n", c3 < 5, c3 == 1); return 0; }
struct A4 { int v4 = 0; A4 &operator=(int i4) { v4 = i4 + 10; return *this; } A4 &operator=(const A4 &o4) { v4 = o4.v4 + 100; return *this; } }; struct B4 : A4 { int w4 = 0; }; struct C4 { int v4 = 0; template <class T4> C4 &operator=(T4 &&t4) { v4 = 7; return *this; } }; struct D4 { operator A4() const { A4 a4; a4.v4 = 5; return a4; } };
int go4() { A4 a4, b4; a4 = 3; b4 = a4; printf("%d %d ", a4.v4, b4.v4); B4 x4, y4; x4.v4 = 1; y4 = x4; printf("%d ", y4.v4); C4 c4, d4; c4 = d4; printf("%d ", c4.v4); c4 = 4; printf("%d ", c4.v4); const C4 e4; c4.v4 = 1; c4 = e4; printf("%d ", c4.v4); a4 = D4(); printf("%d\n", a4.v4); return 0; }
struct A5 { int v5 = 1; A5 &operator++() { v5 += 1; return *this; } A5 operator++(int) { A5 t5 = *this; v5 += 10; return t5; } }; struct B5 { int v5 = 1; }; B5 &operator++(B5 &b5) { b5.v5 += 2; return b5; } B5 operator++(B5 &b5, int) { B5 t5 = b5; b5.v5 += 20; return t5; } enum E5 { e0_5, e1_5 }; E5 &operator++(E5 &e5) { e5 = e1_5; return e5; }
struct R5 { int &r5; operator int &() const { return r5; } };
int go5() { A5 a5; ++a5; a5++; B5 b5; ++b5; b5++; E5 e5 = e0_5; ++e5; int i5 = 1; R5 r5{i5}; r5 += 4; ++r5; r5++; printf("%d %d %d %d\n", a5.v5, b5.v5, e5, i5); return 0; }
struct C6 { operator int() const { return 1; } }; struct D6 { operator double() const { return 1; } }; enum E6 { e0_6, e1_6 }; int operator&(E6) { return 10; }
int go6() { C6 c6; const C6 cc6; D6 d6; auto r6 = cc6 <=> std::move(c6); printf("%d %d %d\n", r6 == 0, (c6 <=> 2) < 0, (d6 <=> 0.5) > 0); E6 e6 = e1_6; printf("%d\n", &e6); return 0; }
namespace s0_7 { struct A7 { int a7 = 0; }; struct C7 { operator A7() const; }; inline C7::operator A7() const { A7 a7; a7.a7 = 4; return a7; } int f7(A7 x7) { return x7.a7; } }
namespace s1_7 { struct A7 { int a7 = 0; }; struct C7 { operator A7() const; }; inline C7::operator A7() const { A7 a7; a7.a7 = 5; return a7; } int f7(A7 x7) { return x7.a7; } template <class T7> int g7(const T7 &t7) { return f7(t7); } struct H7 { template <class T7> int operator+(T7) const { return 1; } int operator+(A7 x7) const { return x7.a7; } }; int run7() { C7 c7; auto l7 = [](auto &&u7, auto &&w7) { return static_cast<decltype(u7)>(u7) + static_cast<decltype(w7)>(w7); }; return l7(H7(), A7()) + f7(c7); } }
int go7() { s0_7::C7 a7; s1_7::C7 b7; printf("%d %d %d %d\n", s0_7::f7(a7), s1_7::f7(b7), s1_7::g7(b7), s1_7::run7()); return 0; }
namespace s0_8 { struct A8 { A8(int) { } A8() { } int a8 = 0; }; struct C8 { operator A8() const; }; inline C8::operator A8() const { return A8(); } int operator+(A8, A8) { return 7; } void run8() { C8 c8; auto l8 = [](auto &&u8, auto &&w8) { return static_cast<decltype(u8)>(u8) + static_cast<decltype(w8)>(w8); }; printf("%d ", l8(A8(), c8)); } }
namespace s4_8 { struct A8 { A8(int) { } A8() { } int a8 = 0; }; struct C8 { operator A8() const; }; inline C8::operator A8() const { return A8(); } int operator+(A8, A8) { return 8; } void run8() { C8 c8; auto l8 = [](auto &&u8, auto &&w8) { return static_cast<decltype(u8)>(u8) + static_cast<decltype(w8)>(w8); }; printf("%d\n", l8(A8(), C8())); } }
int go8() { s0_8::run8(); s4_8::run8(); return 0; }
struct A9 { int a9 = 0; }; struct C9 { operator A9() const; }; inline C9::operator A9() const { A9 a9; a9.a9 = 4; return a9; } int f9(A9 x9) { return x9.a9; }
int go9() { C9 c9; printf("%d\n", f9(c9)); return 0; }
namespace s0_10 { struct A10 { int a10 = 0; }; struct C10 { operator A10() const; }; inline C10::operator A10() const { A10 a10; a10.a10 = 4; return a10; } int f10(A10 x10) { return x10.a10; } }
int go10() { s0_10::C10 a10; printf("%d\n", s0_10::f10(a10)); return 0; }
namespace s0_11 { struct A11 { int a11 = 0; }; struct C11 { operator A11() const; }; inline C11::operator A11() const { A11 a11; a11.a11 = 4; return a11; } int f11(A11 x11) { return x11.a11; } }
namespace s1_11 { struct A11 { int a11 = 0; }; struct C11 { operator A11() const; }; inline C11::operator A11() const { A11 a11; a11.a11 = 5; return a11; } int f11(A11 x11) { return x11.a11; } }
int go11() { s0_11::C11 a11; s1_11::C11 b11; printf("%d %d\n", s0_11::f11(a11), s1_11::f11(b11)); return 0; }
namespace s0_12 { struct A12 { int a12 = 0; }; struct C12 { int g12(A12); operator A12() const; }; inline C12::operator A12() const { A12 a12; a12.a12 = 4; return a12; } int C12::g12(A12 x12) { return x12.a12; } int f12(A12 x12) { return x12.a12; } }
namespace s1_12 { struct A12 { int a12 = 0; }; struct C12 { int g12(A12); operator A12() const; operator int() const; }; C12::operator A12() const { A12 a12; a12.a12 = 5; return a12; } int C12::g12(A12 x12) { return x12.a12 + 1; } C12::operator int() const { return 9; } int f12(A12 x12) { return x12.a12; } }
int go12() { s0_12::C12 a12; s1_12::C12 b12; printf("%d %d %d %d\n", a12.g12(s0_12::A12()), b12.g12(s1_12::A12()), s1_12::f12(b12), (int)b12); return 0; }
struct A13 { int f13 = 1; int operator()(A13) const { return 1; } int operator()(int) { return 3; } }; struct B13 : A13 { template <class T13> int operator()(T13) const { return 2; } }; struct C13 { operator int() const { return 1; } }; enum E13 { e0_13, e1_13 };
int go13() { A13 a13; const A13 ca13; B13 b13; const B13 cb13; C13 c13; const char *s13 = "abc"; printf("%d %d %d %d %d ", cb13(c13), b13(a13), ca13(a13), a13(a13), a13(1)); printf("%s %s %c %ld\n", s13 + c13, c13 + s13, s13[c13], (s13 + 2) - s13); printf("%d\n", e1_13 + c13); return 0; }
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
}
