extern "C" int printf(const char *, ...);
namespace a { int v = 1; int f() { return v; } struct S { int k = v; int h(); }; int S::h() { return k + v; } namespace d { int w() { return v; } int v = 11; int x() { return v; } struct S { int q = v; }; S mk() { return S(); } } int y() { return d::v + v; } using d::x; }
namespace b { int v = 2; int f() { return v; } struct S { int k = v; int h(int v) { return v + a::v; } int v2() { { int v = 9; } return v; } }; int z() { using namespace a; return b::v * 10 + a::d::x(); } int z2() { using a::f; int r = f(); { using b::f; r = r * 10 + f(); } return r * 10 + f(); }
 int z3() { namespace q = a::d; return q::v; } struct T : a::S { int g() { return k + v; } }; }
namespace c { using namespace a; int g() { return v; } int g2() { int r = v; { using b::v; r = r * 10 + v; } return r * 10 + v; } } namespace c { using b::S; S s; int g3() { return s.k; } }
using a::d::S; int top() { return sizeof(S) + S().q; }
namespace { int hid = 5; int v3() { return hid; } } namespace e { int hid = 6; int v3() { return hid; } } int hh() { return v3() * 10 + e::v3(); }
int main() { printf("%d %d %d %d %d %d\n", a::f(), a::S().h(), a::d::w(), a::d::x(), a::d::mk().q, a::y()); printf("%d %d %d %d %d %d %d\n", b::f(), b::S().h(5), b::S().v2(), b::z(), b::z2(), b::z3(), b::T().g()); printf("%d %d %d %d %d %d\n", c::g(), c::g2(), c::g3(), top(), hh(), a::x()); }
