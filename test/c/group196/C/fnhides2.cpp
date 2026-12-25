// 1.6.214: a function and a class of one name, in one scope and in two ([basic.scope.hiding]/2, [basic.lookup.qual]/1)
namespace a { struct Q { int a; }; int Q(int x) { return x * 2; } int Q() { return 12; } enum E { a, b }; int E(int x) { return x + 1; } typedef int T; }
namespace b { struct S { int a; }; namespace m { int S(int x) { return x; } } int g(); } int S(int x) { return x * 2; } int b::g() { struct S q = { 2 }; return q.a + ::S(1) + m::S(5); }
struct A { static int R(int) { return 1; } struct R { int k; }; struct P { int a; }; int P(int x) { return x * 3; } int g() { return R(2) + P(3); } };
int main() { using a::Q; struct Q q = { 1 }; b::S s = { 3 }; A o; int r = a::Q(6) + a::Q() + Q() - q.a - 35; r += S(s.a) + ::S(1) + b::m::S(3) - 11; r += a::E(3) + a::T(4) - 8; r += b::g() - 9; r += A::R(2) + o.P(3) + o.g() - 20; return r; }
