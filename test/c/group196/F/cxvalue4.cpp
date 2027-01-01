struct B { virtual constexpr int f() const { return 1; } }; struct D : B { constexpr int f() const override { return 2; } }; constexpr D d; constexpr const B &b = d; static_assert(b.f() == 2); static_assert(d.f() == 2); constexpr int g(const B &x) { return x.f(); } static_assert(g(d) == 2);
int main() { return 0; }
