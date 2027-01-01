#include <cstdio>
struct B { int x; int y = 4; };
struct P { int a, b; };
constexpr B b1{1, 2}; constexpr B b2{b1}, b3 = {b1}; constexpr B b4{B{5, 6}}; constexpr P p1{1, 2}, p2{p1}, p3{P{7, 8}};
static_assert(b2.y == 2 && b3.y == 2 && b4.y == 6 && p2.b == 2 && p3.b == 8);
const B c1{b1}; B c2{b1}; P d1{p1};
struct H { B b; P p; constexpr H(const B &x, P y) : b{x}, p{y} {} };
constexpr H h(b1, p1); static_assert(h.b.y == 2 && h.p.b == 2);
int main() { B e{b1}; P f{p1}; printf("%d %d %d %d %d %d\n", c1.y, c2.y, d1.b, e.y, f.b, h.b.x); }
