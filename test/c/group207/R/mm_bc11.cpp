// an object of a braced list that the class's own move takes: made of the items
#include <cstdio>
struct K3 { int a; K3(unsigned *) : a(1) {} K3(int, int) : a(2) {} ~K3() { printf("~%d ", a); } };
struct K4 { int a; K4(int, int) : a(3) {} };
struct K5 { int a; K5(int x) : a(x) {} K5(const K5 &) : a(7) {} };
struct K6 { int a; template <class T> K6(T *) : a(5) {} K6(int, int) : a(6) {} };
struct P { int x, y; }; struct F { int operator()(P p) { return p.x + p.y; } };
struct H { K3 k; K4 l; H() : k({1, 2}), l({3, 4}) {} };
K4 g({1, 2}); static K6 g6({1, 2});
int fn() { F K6; return K6({30, 4}); }
int main() { printf("%d\n", fn()); K4 m({1, 2}); K3 l({1, 2}); K5 k({4}); K6 n({1, 2});
  K3 *p = new K3({1, 2}); printf("%d %d %d %d %d %d %d\n", l.a, m.a, k.a, n.a, p->a, g.a, g6.a); delete p;
  printf("%d %d %d\n", K3({1, 2}).a, K4({1, 2}).a, K6({1, 2}).a); H h; static K4 s({1, 2}); printf("%d %d %d\n", h.k.a, h.l.a, s.a); }
