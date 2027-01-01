struct S { int v; S(int k) : v(k) {} };
struct A { virtual int f() const { return 1; } };
struct B : virtual A { constexpr B() {} };
struct V : A { constexpr int f() const override { return 2; } };
constexpr int g1() { }
constexpr void g2() { }
constexpr int g3(int k) { if (k) return 1; }
int gl = 1; int nc() { return 1; }
constexpr int g5() { return gl; }
constexpr int g6() { return nc(); }
constexpr int g7() { throw 1; }
constexpr int g8() { return 1 / 0; }
constexpr int g9() { int *p = new int(1); delete p; return 1; }
constexpr int g10(int k) { return nc() + k; }
constexpr int g11(int k) { return k ? nc() : 1; }
constexpr int g12(int k) { int a[2] = {1, 2}; return a[5] + k; }
struct M { static constexpr int s1() { return nc(); } constexpr int m() const { return nc(); } constexpr M() : x(nc()) {} constexpr M(int k) : x(k) { static int q; } int x; };
constexpr int g14() { auto l = [] { static int z = 1; S s(1); return z; }; return 2; }
constexpr int g15() { for (S s(1); ; ) return 1; }
constexpr int g16() { struct Q { S s; }; typedef int I; using J = int; static_assert(true); extern int zz; return 1; }
int main() { return 0; }
