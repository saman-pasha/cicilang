extern "C" int printf(const char *, ...);
namespace a { enum e { x = 3, y = 4 }; struct C { int v; operator int() const { return v; } }; } struct G { int v; };
int operator+(a::e, a::e) { return 100; } int operator+(a::C, a::C) { return 200; } int operator-(a::C, a::C) { return 300; } int operator+(G p, G q) { return p.v * q.v; }
namespace b { struct K {}; int operator+(K, K) { return 1; } int g(a::e t, a::e s) { return t + s; } int h(a::C t, a::C s) { return t + s; } int k(a::C t, a::C s) { return t - s; } int m(a::e t) { return t + a::y; } int o(G t) { return t + t; } }
int main() { a::C p{5}, q{6}; printf("%d %d %d %d %d %d %d\n", b::g(a::x, a::y), b::h(p, q), b::k(p, q), b::m(a::x), a::x + a::y, p + q, b::o(G{7})); }
