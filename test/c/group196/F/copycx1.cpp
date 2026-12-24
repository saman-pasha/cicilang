struct B { int x; int y = 4; };
constexpr B b1{1, 2};
struct H { B b; constexpr H(const B &x) : b(x) {} };
constexpr H h(b1); static_assert(h.b.y == 2);
struct J { B b; constexpr J() : b(b1) {} };
constexpr J j; static_assert(j.b.y == 2);
constexpr B f(const B &x) { B y = x; B z(y); return z; }
static_assert(f(b1).y == 2);
