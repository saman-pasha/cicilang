#include <memory>
#include <string>
#include <utility>
extern "C" int printf(const char *, ...);
struct B1 { int bm1 = 0; }; struct G1 { G1(const B1 &&) : v1(3) { } int v1; }; int rtake1(const G1 &q1) { return q1.v1; } int xtake1(G1 &&q1) { return q1.v1; } int go1() { B1 b1; return rtake1(std::move(b1)) - 3 + xtake1(std::move(b1)) - 3; }
struct B2 { int bm2 = 0; }; struct G2 { G2(const B2 &&) : v2(3) { } int v2; }; int rtake2(const G2 &q2) { return q2.v2; } int xtake2(G2 &&q2) { return q2.v2; } int go2() { B2 b2; return rtake2(static_cast<B2 &&>(b2)) - 3 + xtake2(B2{}) - 3; }
struct B3 { int bm3 = 0; }; struct G3 { G3(B3 &&) : v3(3) { } int v3; }; int rtake3(const G3 &q3) { return q3.v3; } int xtake3(G3 &&q3) { return q3.v3; } int go3() { B3 b3; return rtake3(std::move(b3)) - 3 + xtake3(std::move(b3)) - 3; }
struct B4 { int bm4 = 0; }; struct G4 { G4(B4) : v4(3) { } int v4; }; int rtake4(const G4 &q4) { return q4.v4; } int xtake4(G4 &&q4) { return q4.v4; } int go4() { B4 b4; const G4 &r4 = std::move(b4); return rtake4(std::move(b4)) - 3 + xtake4(std::move(b4)) - 3 + r4.v4 - 3; }
struct B5 { int bm5 = 0; }; struct G5 { G5(const B5 &) : v5(3) { } int v5; }; int rtake5(const G5 &q5) { return q5.v5; } int xtake5(G5 &&q5) { return q5.v5; } int go5() { B5 b5; return rtake5(std::move(b5)) - 3 + xtake5(std::move(b5)) - 3 + rtake5(b5) - 3 + xtake5(b5) - 3; }
struct B6 { int bm6 = 1; B6() = default; B6(const B6 &) = default; B6(B6 &&o6) : bm6(o6.bm6) { o6.bm6 = 0; } ~B6() { } }; struct G6 { B6 b6; G6(B6 &&x6) : b6(std::move(x6)) { } ~G6() { } }; int rtake6(const G6 &q6) { return q6.b6.bm6; } int xtake6(G6 &&q6) { return q6.b6.bm6; } struct H6 { int m6(const G6 &g6) const { return g6.b6.bm6; } H6(const G6 &g6) : v6(g6.b6.bm6) { } H6() : v6(0) { } int v6; }; int go6() { B6 b6, c6, d6, e6; H6 h0_6; H6 h6(std::move(d6)); return rtake6(std::move(b6)) - 1 + xtake6(std::move(c6)) - 1 + b6.bm6 + c6.bm6 + h6.v6 - 1 + d6.bm6 + h0_6.m6(std::move(e6)) - 1 + e6.bm6; }
struct N7 { std::string s7; N7(std::string &&x7) : s7(std::move(x7)) { } N7(std::unique_ptr<int> p7) : s7(std::to_string(*p7)) { } }; int len7(const N7 &n7) { return (int)n7.s7.size(); } int xlen7(N7 &&n7) { return (int)n7.s7.size(); } int go7() { std::string a7 = "abc", b7 = "de"; auto p7 = std::make_unique<int>(1234); return len7(std::move(a7)) - 3 + xlen7(std::move(b7)) - 2 + len7(std::move(p7)) - 4; }
struct V8 { int q8; V8(int x8) : q8(x8) { } }; struct A8 : virtual V8 { template <class T8> A8(T8 x8) : V8((int)x8), v8(1) { } template <class... Ts8> A8(int, Ts8 *...) : V8(1), v8(2) { } int v8; }; struct B8 : A8 { template <class T8> B8(const T8 &t8) : V8(3), A8(t8) { } B8(int) : V8(4), A8(2.5) { } };
struct P8 { int a8; }; struct Q8 { template <class T8> explicit Q8(T8) : v8(1) { } template <class T8> requires (sizeof(T8) > 1) Q8(T8, int = 2) : v8(2) { } int v8; }; int g8(Q8 q8) { return q8.v8; } namespace n8 { template <class T8> struct W8 { T8 t8; template <class U8> W8(const U8 &u8) : t8(u8) { } template <class U8> W8(U8 *, T8) : t8() { } }; }
int go8() { A8 a8(1), b8(2.5), c8(1, &a8); B8 d8(1.5f), e8(1); P8 p8{}; n8::W8<long> w8(3), x8(&p8, 4); return a8.q8 - 1 + b8.q8 - 2 + c8.v8 - 2 + d8.q8 - 3 + e8.q8 - 4 + d8.v8 - 1 + g8(p8) - 2 + (int)w8.t8 - 3 + (int)x8.t8; }
struct D9 { int a9; }; struct G9 { template <class T9> G9(T9) : v9(1) { } template <class T9, class U9> G9(T9, U9 *) : v9(2) { } int v9; }; int f9(G9 g9) { return g9.v9; } int go9() { D9 d9{}; int i9; return f9(d9) + G9(d9, &i9).v9; }
struct D10 { int a10; }; struct G10 { explicit G10(D10) : v10(0) { } template <class T10, class U10 = int> G10(T10) : v10(1) { } int v10; }; int f10(G10 g10) { return g10.v10; } int go10() { D10 d10{}; return f10(d10) - 1 + G10(d10).v10; }
template <class T11> int f11(T11 *) { return 1; } template <class T11> int f11(T11, int = 0) { return 2; } template <class T11> int g11(T11) { return 1; } template <class T11, class... U11> int g11(T11, U11...) { return 2; } template <class T11> int h11(T11, T11 *) { return 1; } template <class T11, class U11> int h11(T11, U11, int = 3) { return 2; }
struct S11 { template <class T11> int m11(T11 *) { return 1; } template <class T11> int m11(T11, int = 0) { return 2; } template <class... T11> int m11(int, T11...) { return 3; } template <class T11> static int s11(T11) { return 1; } template <class... T11> static int s11(int, T11 *...) { return 2; } template <class T11> int k11(T11) const { return 1; } template <class T11, class... U11> int k11(T11, U11...) const { return 2; } };
int go11() { int i11 = 0; S11 s11; return f11(&i11) - 1 + f11(1) - 2 + g11(1) - 1 + g11(1, 2) - 2 + h11(1, &i11) - 1 + h11(1, 2) - 2 + s11.m11(&i11) - 1 + S11::s11(1) - 2 + S11::s11('a') - 1 + s11.k11(3) - 1 + s11.k11(1, 2) - 2; }
template <class T12> int f12(T12, ...) { return 1; } template <class T12> int f12(T12) { return 2; } template <class... T12> int g12(T12...) { return 1; } template <class T12> int g12(T12, ...) { return 2; } int go12() { return g12(1); }
template <class T13> int f13(const T13 &, int = 1) { return 1; } template <class T13, class U13> int f13(const T13 &, const U13 &) { return 2; } template <class T13> int f13(const T13 &) { return 3; } int go13() { return f13(1, 2); }
struct B14 { int a14 = 0; int b14 = 0; }; struct D14 : B14 { int c14 = 0; }; int go14() { D14 d14[2] = {{1, 2, 3}, {4, 5, 6}}; return d14[1].c14 - 6; }
struct B15 { int a15 = 0; int b15 = 0; }; struct D15 : B15 { int c15 = 0; }; int go15() { D15 d15{1, 2, 3}; return d15.c15 - 3; }
struct B16 { int a16 = 0; int b16 = 0; }; struct D16 { B16 x16; int c16 = 0; }; int go16() { D16 d16[2] = {{1, 2, 3}, {4, 5, 6}}; D16 e16[2] = {1, 2, 3, 4, 5, 6}; return d16[1].c16 - 6 + e16[1].c16 - 6 + d16[0].x16.b16 - 2; }
struct B17 { int a17 = 0; int b17 = 0; }; struct D17 : B17 { int c17 = 0; }; D17 g17[2] = {{1, 2, 3}, {4, 5, 6}}; struct H17 { D17 d17[2]; }; int f17(const D17 (&d17)[2]) { return d17[1].c17; } int go17() { static D17 s17[2] = {{1, 2, 3}, {4, 5, 6}}; H17 h17{{{1, 2, 3}, {4, 5, 6}}}; D17 *p17 = new D17[2]{{1, 2, 3}, {4, 5, 6}}; int r17 = p17[1].c17; delete[] p17; return g17[1].c17 - 6 + s17[1].c17 - 6 + h17.d17[1].c17 - 6 + f17({{1, 2, 3}, {4, 5, 6}}) - 6 + r17 - 6; }
struct B18 { int a18; int b18; }; struct D18 : B18 { int c18; }; int go18() { D18 e18[2] = {1, 2, 3, 4, 5, 6}; D18 f18[] = {{1, 2, 3}, 4, 5, 6, {{7}, 8}}; return e18[1].c18 - 6 + e18[0].b18 - 2 + f18[1].c18 - 6 + f18[2].c18 - 8 + (int)(sizeof f18 / sizeof *f18) - 3; }
struct B19 { int a19 = 0; int b19 = 0; }; struct D19 : B19 { int c19 = 0; }; D19 g19[2] = {{1, 2, 3}, {4, 5, 6}}; int go19() { return g19[1].c19 - 6; }
struct B20 { int a20 = 0; int b20 = 0; }; struct D20 : B20 { int c20 = 0; }; int f20(const D20 (&d20)[2]) { return d20[1].c20; } int go20() { return f20({{1, 2, 3}, {4, 5, 6}}) - 6; }
struct B21 { int a21 = 0; int b21 = 0; }; struct D21 : B21 { int c21 = 0; }; int go21() { D21 *p21 = new D21[2]{{1, 2, 3}, {4, 5, 6}}; int r21 = p21[1].c21; delete[] p21; return r21 - 6; }
struct B22 { int a22 = 0; int b22 = 0; }; struct D22 : B22 { int c22 = 0; }; struct H22 { D22 d22[2]; }; int go22() { H22 h22{{{1, 2, 3}, {4, 5, 6}}}; return h22.d22[1].c22 - 6; }
struct B23 { int a23; int b23; }; struct D23 : B23 { int c23; }; int go23() { D23 e23[2] = {1, 2, 3, 4, 5, 6}; return e23[1].c23 - 6 + e23[0].b23 - 2; }
struct B24 { int a24; int b24; }; struct D24 : B24 { int c24; }; int go24() { D24 f24[] = {{1, 2, 3}, 4, 5, 6, {{7}, 8}}; return f24[1].c24 - 6 + f24[2].c24 - 8 + (int)(sizeof f24 / sizeof *f24) - 3; }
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
