extern "C" int printf(const char *, ...);
struct B1 { int bm1 = 0; }; struct Y1 { operator B1() const { return {}; } operator bool() { return true; } };
struct G1 { G1(unsigned short) : v1(2) { } G1(...) : v1(99) { } int v1; }; int go1() { Y1 y1; G1 g1(y1); return g1.v1; }
struct B2 { int bm2 = 0; }; struct Y2 { operator B2() const { return {}; } operator bool() { return true; } };
struct G2 { G2(unsigned short) : v2(2) { } G2(...) : v2(99) { } int v2; }; int go2() { Y2 y2; return G2(y2).v2; }
struct B3 { int bm3 = 0; }; struct Y3 { operator B3() const { return {}; } operator bool() { return true; } };
struct G3 { G3(unsigned short) : v3(2) { } G3(...) : v3(99) { } G3(const G3 &g3) : v3(g3.v3 + 1000) { } int v3; }; int go3() { Y3 y3; G3 g3(y3); return g3.v3; }
struct Y4 { operator int() { return 3; } }; struct G4 { G4(long a4) : v4((int)a4) { } int v4; }; int f4(G4 g4) { return g4.v4; } int go4() { Y4 y4; G4 g4 = y4; return g4.v4 - 3; }
struct Y5 { operator int() { return 3; } }; struct G5 { G5(long a5) : v5((int)a5) { } int v5; }; int f5(G5 g5) { return g5.v5; } int go5() { Y5 y5; return f5(y5); }
struct S6 { int f6(int &) const { return 1; } int f6(const int &) { return 2; } }; int go6() { S6 s6; int i6 = 1; return s6.f6(i6); }
struct S7 { int f7(int) const & { return 1; } int f7(int) && { return 2; } int h7(long) const & { return 1; } int h7(int) & { return 2; } template <class T7> int k7(T7) const { return 1; } int k7(int) { return 2; } template <class T7> int k7(T7 *) { return 3; } };
int go7() { S7 s7; const S7 cs7{}; int i7; return S7{}.f7(1) - 2 + s7.f7(1) - 1 + S7{}.h7(1) - 1 + s7.h7(1) - 2 + cs7.k7(1) - 1 + s7.k7(1) - 2 + s7.k7(&i7) - 3 + cs7.k7(&i7) - 1 + s7.k7('a') * 0; }
struct S8 { int g8() { return 1; } }; int go8() { const S8 s8{}; return s8.g8(); }
struct S9 { int g9(int) { return 1; } int g9(char *) { return 2; } }; int go9() { const S9 s9{}; return s9.g9(1); }
struct S10 { int g10(int) { return 1; } int g10(char *) const { return 2; } }; int go10() { const S10 s10{}; return s10.g10(1); }
struct Z11 { explicit Z11(int) { } Z11() { } }; struct G11 { int f11(Z11) const { return 1; } }; int go11() { G11 g11; return g11.f11({1}); }
struct Z12 { explicit Z12(int) { } Z12() { } }; struct G12 { int f12(Z12) const { return 1; } int f12(const char *) { return 2; } }; int go12() { G12 g12; return g12.f12({1}); }
struct Z13 { explicit Z13(int) { } Z13(long) { } }; int f13(Z13) { return 1; } int f13(const char *) { return 2; } int go13() { return f13({1}); }
struct Z14 { explicit Z14(int) { } Z14(long) { } }; int f14(Z14) { return 1; } int go14() { Z14 z14 = {1}; return f14({1}); }
struct Z15 { explicit Z15(int) { } Z15() { } }; int f15(Z15) { return 1; } int go15() { return f15({1}); }
struct Z16 { explicit Z16(int) { } Z16() { } }; int f16(const Z16 &) { return 1; } struct G16 { G16(Z16, int) { } }; int go16() { G16 g16({1}, 2); return f16({1}); }
int main() { return 0; }
