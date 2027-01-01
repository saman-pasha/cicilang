struct A { virtual int f() const { return 1; } };
struct B : virtual A { constexpr B() {} constexpr int k() { return 1; } static constexpr int z() { return 1; } };
struct V { virtual constexpr int f() const { return 2; } };
struct E1 { consteval int g() { return 1; } };
int nc();
consteval int h1() { return nc(); }
consteval int h2() { static int z; return 1; }
struct S { S(int); };
consteval int h3() { S s(1); return 1; }
consteval int h4(S s) { return 1; }
consteval S h5() { return S(1); }
consteval int h6() { }
struct M { consteval M() : x(nc()) {} int x; };
constexpr int h7() { static constexpr int z = 1; static const int q = 2; return z + q; }
constexpr int h8(int k) { switch (k) { case 1: { static int z = 1; } } return 1; }
constexpr int h9(int k) { if (k) goto l; l: return 1; }
constexpr int ha() { extern int kk; return 1; }
constexpr auto hb() { return nc(); }
