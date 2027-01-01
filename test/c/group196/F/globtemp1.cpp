struct M { int v; constexpr M(int v) : v(v) {} constexpr M operator^(int e) const { return M(v * e); } constexpr M tw() const { return M(v * 2); } };
constexpr M a = M(3) ^ 4; static_assert(a.v == 12);
constexpr M b = M(3).tw(); static_assert(b.v == 6);
constexpr M c = a ^ 2; static_assert(c.v == 24);
M d = M(3) ^ 4; const M e = d;
int main() { constexpr M f = M(5) ^ 2; return d.v - 12 + f.v - 10 + e.v - 12; }
