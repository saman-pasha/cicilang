extern "C" int printf(const char *, ...);
namespace s1 { enum E1 { A1, B1 }; int to1(E1 e1){ return e1+3; } E1 me1(){ return B1; } enum class K1 { A1, B1 }; int tk1(K1 k1){ return (int)k1+3; } E1 ge1=B1; int cnt1 = 4; int ti1(int){ return 9; } }
int go1(){ auto k1=s1::K1::B1; s1::E1 e1 = s1::A1; auto k2_1 = k1; int r1 = to1(s1::me1()) + tk1(k1) + tk1(s1::K1::A1) + to1(s1::B1) + to1(e1) + to1(s1::ge1) + tk1(k2_1); printf("%d\n", r1); return 0; }
namespace app2 { struct E2 {}; namespace d2 { int boost2(E2&){ return 0; } } }
int go2(){ app2::E2 g2; return boost2(g2); }
namespace n3 { struct X3{}; int f3(X3){ return 0; } }
int go3(){ n3::X3 x3; return (f3)(x3); }
namespace n4 { struct X4{}; int f4(X4){ return 0; } }
int go4(){ n4::X4 x4; return (n4::f4)(x4) + f4(x4); }
namespace n5 { struct X5{}; namespace m5 { int f5(X5){ return 0; } int f5(X5, int){ return 0; } } using m5::f5; }
int go5(){ n5::X5 x5; return f5(x5); }
namespace n6 { struct X6{}; inline namespace m6 { int f6(X6){ return 0; } } }
int go6(){ n6::X6 x6; return f6(x6); }
namespace a7 { int f7; } namespace b7 { int f7; } using namespace a7; using namespace b7;
int go7(){ f7 = 1; return f7; }
int v8 = 1; namespace a8 { int v8 = 2; typedef int T8; } using namespace a8; typedef long T8;
int go8(){ T8 t8 = 0; return v8; }
namespace a9 { typedef int T9; int k9; } namespace b9 { typedef int T9; using a9::k9; } using namespace a9; using namespace b9;
int go9(){ T9 t9 = 0; return k9 + t9; }
namespace a10 { template <class T10> struct V10 { T10 t10; }; } namespace b10 { template <class T10> struct V10 { T10 t10; }; } using namespace a10; using namespace b10;
int go10(){ V10<int> v10; return 0; }
int u11 = 1; namespace a11 { int u11 = 2; } namespace c11 { using namespace a11; int g11() { return u11; } } namespace d11 { int u11 = 3; using namespace a11; int g11() { return u11; } }
int go11(){ int u11 = 4; using namespace a11; { return u11 + ::u11 + a11::u11; } }
struct S12 { mutable int a12; int b12; };
int go12(){ const auto [a12,b12]=S12{1,2}; const S12 s12{3, 4}; auto &[c12, d12] = s12; b12=5; d12 = 6; return a12+b12; }
struct A13 { struct B13; int o13 = 1; }; struct A13::B13 { int v13=2; struct C13; }; struct A13::B13::C13 : B13 { int w13=3; }; struct A13::B2_13 : A13 { int z13 = 4; };
int go13(){ A13::B13::C13 c13; return c13.v13 * 10 + c13.w13; }
int main() { return 0; }
