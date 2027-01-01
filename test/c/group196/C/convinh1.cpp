#include <cstdio>
struct S { int v; };
S gs{1}; int gi = 2;
struct B { operator S &() const { return gs; } operator int &() const { return gi; } };
struct D : B { int q; };
struct E { template <class T> operator T &() const { return *reinterpret_cast<T *>(&gs); } };
struct F : E { };
void f(S &s) { s.v++; }
void g(int &i) { i++; }
int main() {
  B b; D d; E e; F ff;
#define P(x) x; printf("%s %d %d\n", #x, gs.v, gi)
  P(f(b)); P(f(d)); P(f(e)); P(f(ff)); P(g(b)); P(g(d)); P(g(e)); P(g(ff));
  void (*pf)(S &) = f; void (*pg)(int &) = g;
  P(pf(b)); P(pf(d)); P(pf(e)); P(pg(b)); P(pg(d)); P(pg(e));
  S &r = d; r.v = 40; P(0); S &r2 = b; r2.v++; P(0); S &r3 = e; r3.v++; P(0); int &ri = d; ri++; P(0);
}
