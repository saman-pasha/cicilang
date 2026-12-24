extern "C" int printf(const char *, ...);
namespace a { struct S { int v; }; namespace in { struct T { int v; }; } S operator-(S x, S y) { return S{x.v - y.v}; } }
int operator+(a::S x, a::S y) { return x.v + y.v; } struct G { int v; }; int operator+(G x, G y) { return x.v * y.v; } int operator*(a::S x, a::S y) { return x.v * y.v; }
namespace b { struct K {}; int operator+(K, K) { return 5; } int g(G t, G s) { return t + s; } int h(a::S t, a::S s) { return (t - s).v + t * s; } int j(K k) { return k + k; } }
namespace c { using ::operator+; struct K {}; int operator+(K, K) { return 5; } int g(a::S t, a::S s) { return t + s; } }
namespace d { struct K {}; int operator+(K, K) { return 6; } int g(a::S t, a::S s) { using ::operator+; return t + s; } int h(a::S t, a::S s) { return ::operator+(t, s); } namespace e { int m(K k) { return k + k; } } }
namespace f { int g(a::S t, a::S s) { return t + s; } namespace x { int g(a::S t, a::S s) { return t + s; } } } struct P { a::S operator+(int) const { return a::S{1}; } int q(a::S t) { return t + t; } };
int main() { a::S t{3}, s{4}; G u{5}; printf("%d %d %d %d %d %d %d %d %d %d\n", b::g(u, u), b::h(t, s), b::j(b::K()), c::g(t, s), d::g(t, s), d::h(t, s), d::e::m(d::K()), f::g(t, s), f::x::g(t, s), P().q(t)); }
