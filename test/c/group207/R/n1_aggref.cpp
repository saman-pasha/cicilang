int x; struct R { int &r; }; constexpr R r = { x };
static_assert(&r.r == &x);
constexpr const int *p = &r.r; static_assert(p == &x);
struct R2 { const int &a; int b; }; constexpr int z = 5; constexpr R2 r2 = { z, 7 }; static_assert(r2.a == 5); static_assert(r2.b == 7); static_assert(&r2.a == &z);
struct R3 { int &r; constexpr R3(int &i) : r(i) { } }; constexpr R3 r3(x); static_assert(&r3.r == &x);
int main() { static_assert(&r.r == &x); static_assert(&r.r != &z); return r.r; }
