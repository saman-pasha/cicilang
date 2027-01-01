// 1.6.214: a base sub-object in a constant expression, of plain structs and of classes
struct A { int a; }; struct B { char b; }; struct C : A, B { constexpr C(int x, char y) : A{x}, B{y} {} }; constexpr C k(3, 'c');
static_assert(k.a == 3);
static_assert(k.b == 'c');
constexpr const B &r = k;
static_assert(r.b == 'c');
constexpr char g(const B &l) { return l.b; }
static_assert(g(k) == 'c');
struct D : A, B { int d; }; constexpr D d{{1}, {'x'}, 2};
static_assert(d.b == 'x');
static_assert(g(d) == 'x');
static_assert(static_cast<const B &>(d).b == 'x');
constexpr const B *p = &d;
static_assert(p->b == 'x');
struct P { int a; constexpr P(int x) : a(x) {} }; struct Q { char b; constexpr Q(char x) : b(x) {} }; struct R : P, Q { constexpr R(int x, char y) : P(x), Q(y) {} }; constexpr R z(3, 'c');
constexpr char h(const Q &l) { return l.b; }
static_assert(h(z) == 'c');
int main() {}
