#include <functional>
struct B { std::reference_wrapper<int> r; }; struct C { int k = 3; B b; }; struct D : B {}; struct E { std::reference_wrapper<int> r; E(int &x) : r(x) {} };
struct NoD { ~NoD() = delete; }; struct PD { private: ~PD(); };
struct A { std::pair<int, NoD> p; }; struct A2 { std::pair<PD, int> p; }; struct OK { std::pair<int, double> p; std::function<int(int)> f; };
static_assert(!std::is_default_constructible<A>::value && !std::is_default_constructible<A2>::value, "a"); static_assert(!std::is_default_constructible<B>::value && !std::is_default_constructible<C>::value, "b");
static_assert(!std::is_default_constructible<D>::value && !std::is_default_constructible<E>::value && std::is_default_constructible<OK>::value, "c");
static_assert(!std::is_destructible<A>::value && !std::is_destructible<A2>::value && std::is_destructible<B>::value && std::is_destructible<OK>::value, "d");
int main() { int x = 4; E e(x); B b{x}; C c{5, {x}}; OK k; k.p.first = 2; return e.r + b.r + c.k + c.b.r + k.p.first; }
