// a temporary bound to a reference to its second base, in a constant (1.6.214): the first base's bytes were read
extern "C" int printf(const char *, ...);
struct A { int a; }; struct B { char b; };
struct D : A, B { int d; constexpr D(int x, char y) : A{x}, B{y}, d(0) {} }; struct Q : A, B { int d; };
constexpr char g(const B &l) { return l.b; } constexpr char r(B &&l) { return l.b; }
constexpr D mk() { return D(1, 'm'); } constexpr Q mq() { return Q{{1}, {'q'}, 2}; }
static_assert(g(D(3, 'c')) == 'c'); static_assert(r(D(3, 'c')) == 'c'); static_assert(g(mk()) == 'm'); static_assert(r(mq()) == 'q');
static_assert(r(Q{{1}, {'z'}, 2}) == 'z'); static_assert(static_cast<const B &>(mk()).b == 'm'); static_assert(static_cast<B &&>(D(2, 'v')).b == 'v');
constexpr D od(7, 'o'); constexpr const D *pd() { return &od; } constexpr char h(const B *p) { return p->b; } static_assert(h(pd()) == 'o');
template <int I, class T> struct Leaf { T v; };
template <class A0, class A1, class A2> struct Tup : Leaf<0, A0>, Leaf<1, A1>, Leaf<2, A2> { constexpr Tup(A0 a, A1 b, A2 c) : Leaf<0, A0>{a}, Leaf<1, A1>{b}, Leaf<2, A2>{c} {} };
template <int I, class T> constexpr T get(const Leaf<I, T> &l) { return l.v; }
static_assert(get<0>(Tup<int, char, double>(1, 'b', 2.5)) == 1); static_assert(get<1>(Tup<int, char, double>(1, 'b', 2.5)) == 'b');
static_assert(get<2>(Tup<int, char, double>(1, 'b', 2.5)) == 2.5);
constexpr int k = g(mk()) + r(mq()); constexpr double z = get<2>(Tup<int, char, double>(1, 'b', 4.5));
int main() { printf("%d %g %c\n", k, z, g(mk())); }
