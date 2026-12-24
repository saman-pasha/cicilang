extern "C" int printf(const char *, ...);
namespace a { enum e { x = 3, y = 4 }; struct C { int v; operator int() const { return v; } }; }
int operator+(a::e, a::e) { return 100; } int operator+(a::C, a::C) { return 200; }
namespace b { struct K {}; namespace { int operator+(K, K) { return 1; } } int g(a::e t, a::e s) { return t + s; } int h(a::C t, a::C s) { return t + s; } int i(K k) { return k + k; } namespace in { int j(a::e t) { return t + a::y; } } }
int main() { a::C p{5}, q{6}; printf("%d %d %d %d %d %d\n", b::g(a::x, a::y), b::h(p, q), b::i(b::K()), b::in::j(a::x), a::x + a::y, p + q); }
