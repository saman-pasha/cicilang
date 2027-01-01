extern "C" int printf(const char *, ...);
struct P1 { int a1; int m1 = 1; int b1; }; int v1(const P1 &p1) { return p1.a1 * 100 + p1.m1 * 10 + p1.b1; }
int f1(const P1 &p1) { return v1(p1); } int g1(P1 p1) { return v1(p1); } int h1(P1 &&p1) { return v1(p1); } P1 k1() { return {.a1 = 1, .b1 = 4}; } struct Q1 { P1 p1; }; struct R1 { P1 p1; R1(P1 q1) : p1(q1) {} R1(int) : p1{.a1 = 2, .b1 = 3} {} };
int go1() { P1 x1{.a1 = 1, .b1 = 4}; P1 y1 = {.a1 = 1, .b1 = 4}; int s1 = v1(x1) - v1(y1); s1 += f1({.a1 = 1, .b1 = 4}) - 114; s1 += g1({.a1 = 1, .b1 = 4}) - 114; s1 += h1({.a1 = 1, .b1 = 4}) - 114; s1 += v1(k1()) - 114; Q1 q1{{.a1 = 1, .b1 = 4}}; s1 += v1(q1.p1) - 114; R1 r1({.a1 = 1, .b1 = 4}); s1 += v1(r1.p1) - 114; R1 t1(3); s1 += v1(t1.p1) - 213; P1 *n1 = new P1{.a1 = 1, .b1 = 4}; s1 += v1(*n1) - 114; delete n1; y1 = {.a1 = 5, .b1 = 6}; s1 += v1(y1) - 516; s1 += v1(P1{.a1 = 1, .b1 = 4}) - 114; Q1 z1{.p1 = {.b1 = 9}}; s1 += v1(z1.p1) - 19; P1 arr1[2] = {{.a1 = 1, .b1 = 4}, {.b1 = 3}}; s1 += v1(arr1[0]) - 114 + v1(arr1[1]) - 13; return s1; }
struct In2 { int p2, q2; }; struct Pt2 { int x2, y2 = 2; In2 in2; }; int sum2(const Pt2 &p2) { return p2.x2 + p2.in2.q2 + p2.y2; }
int go2() { Pt2 a2{.x2 = 10, .in2{1, 2}}; return sum2({.x2 = 10, .in2{1, 2}}) * 2 + sum2(a2); }
struct Tm3 { int s3; struct Pt3 { int h3 = 0, m3 = 0; }; explicit Tm3(int x3) : s3(x3) {} Tm3(Pt3 p3) : s3(p3.h3 * 60 + p3.m3) {}
  operator Pt3() const { return {s3 / 60, s3 % 60}; } };
int go3() { Tm3 u3 = Tm3({.m3 = 5}); Tm3 v3({.h3 = 1, .m3 = 2}); Tm3 w3({3}); Tm3::Pt3 p3 = v3; return u3.s3 + v3.s3 + w3.s3 + p3.h3 * 3 + p3.m3; }
int d4; struct G4 { int a4; ~G4() { d4++; } }; int f4(G4 g4) { return g4.a4; } G4 r4(const G4 &g4) { return g4; } struct H4 { G4 g4; int k4; };
int go4() { { G4 g4{1}; G4 h4 = g4; G4 i4(g4); h4.a4 = 2; i4 = h4; int s4 = f4(g4) + f4(h4) * 2 + r4(i4).a4 * 3 + i4.a4 * 4; G4 v4[2] = {g4, h4}; H4 x4{h4, 5}; H4 y4 = x4; if (s4 + v4[1].a4 + y4.g4.a4 + y4.k4 != 28) return 1; } return d4; }
int d5; struct J5 { int n5 = 0; double z5 = 1.5; J5() {} J5(int i5) : n5(i5) {} ~J5() { d5++; } };
int go5() { { J5 k5; k5 = 7; J5 q5; q5 = k5; k5 = J5(3); if (k5.n5 * 10 + q5.n5 != 37 || q5.z5 != 1.5) return 1; } return d5; }
int d6; struct F6 { int (*f6)(int); char name6[8]; ~F6() { d6++; } }; int tw6(int x6) { return x6 * 2; } int go6() { { F6 a6{tw6, "ab"}; F6 b6 = a6; if (b6.f6(4) != 8 || b6.name6[1] != 'b') return 1; } return d6; }
struct G7 { int a7; ~G7() {} };
int go7() { G7 g7{1}; G7 h7 = g7; return h7.a7; }
struct G8 { int a8; ~G8() {} };
int go8() { G8 g8{1}; G8 h8(g8); return h8.a8; }
struct G9 { int a9; ~G9() {} }; int f9(G9 g9) { return g9.a9; }
int go9() { G9 g9{1}; return f9(g9); }
struct G10 { int a10; ~G10() {} }; G10 r10(const G10 &g10) { return g10; }
int go10() { G10 g10{1}; return r10(g10).a10; }
struct G11 { int a11; ~G11() {} };
int go11() { G11 g11{1}; G11 h11{2}; g11 = h11; G11 v11[2] = {g11, h11}; return v11[1].a11; }
struct G12 { int a12; ~G12() {} }; struct H12 { G12 g12; int k12; };
int go12() { G12 g12{1}; H12 x12{g12, 5}; H12 y12 = x12; return y12.g12.a12 + y12.k12; }
enum class C13 { R13, G13, B13 }; struct H13 { C13 c13 : 3; int z13 = 2; };
int go13() { H13 h13{}; h13.c13 = C13::B13; return h13.z13 + (int)h13.c13; }
enum class C14 { R14, G14, B14 }; struct H14 { C14 c14 : 3; int z14 = 2; };
int go14() { H14 h14; h14.c14 = C14::B14; return h14.z14 + (int)h14.c14; }
enum class C15 { R15, G15, B15 }; struct H15 { C15 c15 : 3; int z15 = 2; unsigned k15 : 4; };
int go15() { H15 h15{C15::B15}; h15.k15 = 3; return h15.z15 + (int)h15.c15 + h15.k15; }
enum E16 { R16, G16, B16 }; struct H16 { E16 c16 : 3; int z16 = 2; bool b16 : 1; };
int go16() { H16 h16{}; h16.c16 = B16; h16.b16 = true; H16 g16 = h16; H16 k16{G16, 5, true}; return h16.z16 + (int)g16.c16 + h16.b16 + k16.c16; }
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
