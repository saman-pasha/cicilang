#include <cstdio>
namespace n { struct A { int v; }; void print(const A &a) { std::printf("n%d ", a.v); } struct B2 : A { }; }
struct D : n::A { }; struct D2 : D { }; typedef n::A TA; struct D3 : TA { };
template <class T> struct D4 : n::A { T t; };
struct Q { int k; }; struct Q2 : Q { };
int main() {
  D d; d.v = 2; print(d); D2 e; e.v = 3; print(e); D3 f; f.v = 4; print(f); D4<int> g; g.v = 5; print(g);
  auto &r = e; print(r); n::B2 b; b.v = 6; print(b);
  std::printf("\n"); return 0;
}
