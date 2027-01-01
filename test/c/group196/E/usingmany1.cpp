extern "C" int printf(const char *, ...);
namespace a { int f(int) { return 1; } struct S { int k; }; } namespace b { int f(double) { return 2; } int g() { return 3; } }
using a::f, b::f,
  b::g;
struct A { int p(int) { return 5; } int q() { return 6; } A(int k) : v(k) {} int v; }; struct B : A { using A::p, A::q, A::A; int p(const char *) { return 7; } };
template <class... Bs> struct O : Bs... { using Bs::operator()...; O(Bs... bs) : Bs(bs)... {} };
int m() { using b::g, a::S; S s{4}; return g() * 10 + s.k; }
int main() { B x(9); printf("%d %d %d %d %d %d %d\n", f(1), f(1.5), g(), x.p(1), x.p("s"), x.q() + x.v, m()); }
