#include <iostream>
#include <string>
namespace n { struct A { int v; }; typedef A B; B b = {3}; struct C { virtual int f() { return 1; } virtual ~C() {} }; typedef C D; D d; int k = 4; typedef int I; I i = 5; }
int &h(int &x) { return x; } int f(n::A &a) { return a.v; } int g(n::C &c) { return c.f(); }
int main() { n::A &a = n::b; n::C &c = n::d; n::B &e = n::b; int &k = n::i; std::string s; std::ostream &o = (s = "x", std::cout); o << f(n::b) + g(n::d) + a.v + c.f() + e.v + k + h(n::i) << s << '\n'; return 0; }
