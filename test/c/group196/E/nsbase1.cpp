#include <cstdio>
namespace n { struct A { int v; }; struct C { int c; C() : c(8) {} int g() { return c; } }; }
typedef n::A TA; struct D3 : TA { }; using UA = n::A; struct D4 : UA { int k; }; typedef n::C TC; struct D5 : TC { };
struct B { int b; }; typedef B TB; struct D6 : TB { };
int main() {
  D5 h; D6 i; i.b = 3; std::printf("%d %d\n", h.g(), i.b);
  D3 f; f.v = 4; D4 g; g.v = 5; g.k = 6; std::printf("%d %d %d\n", f.v, g.v, g.k); return 0;
}
