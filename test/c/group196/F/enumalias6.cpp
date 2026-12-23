extern "C" int printf(const char *, ...);
namespace a { namespace p { enum class K : unsigned char { a, b, none }; } namespace q { enum class K : unsigned char { c, none }; } }
namespace a { class C { using P = p::K; using Q = q::K; P x; Q y; public: C(P u, Q v) : x(u), y(v) {} int f() { if (x == P::b) return 1; if (y == Q::c) return 2; if (x == P::none && y == Q::none) return 3; return 0; } }; }
int main() { a::C c(a::p::K::b, a::q::K::c), d(a::p::K::a, a::q::K::c), e(a::p::K::none, a::q::K::none); printf("%d %d %d\n", c.f(), d.f(), e.f()); return 0; }
