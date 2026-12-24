struct I { int v; constexpr I(int x) : v(x) {} }; struct H { I a; constexpr H(const I &x) : a(x) {} }; struct G { I a; constexpr G(int x) : a(x) {} constexpr G(I x, int) : a(x.v) {} }; struct F { I a, b; constexpr F(I x) : a(x), b(a) {} };
constexpr I i0(3);
constexpr H h1(i0); static_assert(h1.a.v == 3, "");
constexpr G g1(4); static_assert(g1.a.v == 4, "");
constexpr G g2(i0, 1); static_assert(g2.a.v == 3, "");
constexpr F f1(i0); static_assert(f1.b.v == 3, "");
int main() { return h1.a.v + f1.b.v; }
