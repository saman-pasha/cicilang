struct I { int v; double d; constexpr explicit I(int x) : v(x), d(x / 2.0) {} constexpr bool operator==(I o) const { return v == o.v; } constexpr bool eq(const I &o) const { return v == o.v; } }; constexpr I mi(int x) { return I(x * 2); } struct H { I a; constexpr H(I x) : a(x) {} };
constexpr H h(mi(2)); static_assert(h.a.v == 4, "");
constexpr H h2(I(2)); static_assert(h2.a.v == 2, "");
constexpr H h3 = mi(3); static_assert(h3.a.v == 6, "");
constexpr I g = mi(5); static_assert(g == I(10), "");
static_assert(I(3) == I(3), "");
static_assert(mi(3).eq(I(6)), "");
constexpr I tab[] = {mi(1), I(5)}; static_assert(tab[1] == I(5), ""); static_assert(tab[0].d == 1, ""); static_assert(tab[1].d + g.d == 7.5, "");
int main() { }
