struct M { int k; constexpr operator int() const { return 5; } constexpr int rd() const { return 6; } }; struct Em { constexpr operator int() const { return 5; } }; M mk(); Em me();
int main() {
 auto a = M{2}; static_assert(a == 5);
 M b = M{2}; static_assert(b == 5);
 auto c = Em(); static_assert(c == 5);
 Em d = Em(); static_assert(d == 5);
 auto e = me(); static_assert(e == 5);
 Em f = me(); static_assert(f == 5);
 M g = mk(); static_assert(g.rd() == 6);
 Em h; static_assert(h == 5); }
