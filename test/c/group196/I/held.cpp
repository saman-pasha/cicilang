#include <cstdio>
#include <cstdlib>
#include <vector.pl>
struct b0 { vector<int> v; int total() const { int t = 0; for (int x : v) t += x; return t; } };
struct d1 : b0 { int k; d1() { k = 1; } d1(int n) : k(n) { push(v, n); } };
struct b2 { vector<int> u; int j = 4; b2() noexcept {} b2(int k) { push(u, k); } ~b2() { printf("~b2 %zu\n", len(u)); } };
struct d2 : b2 { int m; };
struct d3 : b2 { int m; d3(int q) : b2(q), m(q) {} };
struct d4 : b0, b2 { vector<int> w; };
struct d5 : b2, b0 { int m; d5() noexcept { m = 3; } };
struct ha { int k; d4 c; };
int main() {
  d1 a, b(5); push(a.v, 2); printf("%d %d %d\n", a.total(), b.total(), a.k);
  d2 c; push(c.u, 3); printf("%zu %d\n", len(c.u), c.j);
  d3 d(7); printf("%zu %d\n", len(d.u), d.m);
  d4 e; push(e.w, 1); push(e.v, 9); push(e.u, 9); printf("%d %zu\n", e.total(), len(e.w));
  ha *h = new ha; push(h->c.w, 5); printf("%zu\n", len(h->c.w)); delete h;
  ha g; push(g.c.v, 1); printf("%zu\n", len(g.c.v));
  d5 n; push(n.v, 5); push(n.u, 5); printf("%zu %d\n", len(n.v), n.total());
  return 0;
}
