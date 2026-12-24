struct A { int v; constexpr A(int x) : v(x) {} template <class T> constexpr A(T *, int k) : v(k) {} };
struct B : A { using A::A; };
constexpr B b(3); static_assert(b.v == 3);
constexpr B c((char *)nullptr, 4); static_assert(c.v == 4);
struct E { int v; E(int x) : v(x) {} };
struct F : E { using E::E; };
F f(3);
