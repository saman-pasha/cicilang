// braced arguments beside an ellipsis
#include <cstdio>
struct P { int x, y; };
int p(char, int) { return 1; } int p(P, ...) { return 2; }
struct M { int p(char, int) { return 1; } int p(P, ...) { return 2; } static int q(P, int) { return 3; } static int q(P, ...) { return 4; } };
struct K { int w; K(P, int) : w(1) {} K(P, ...) : w(2) {} K(int, long, ...) : w(3) {} };
int main() { M m;
  printf("%d %d %d\n", p({1}, 2), p({1, 2}, 3), p({1, 2}, 3, 4));
  printf("%d %d %d\n", m.p({1}, 2), m.p({1, 2}, 3), m.p({1, 2}, 3, 4));
  printf("%d %d %d\n", M::q({1, 2}, 3), M::q({1, 2}), M::q({1, 2}, 3, 4));
  printf("%d %d %d %d\n", K({1, 2}, 3).w, K({1, 2}, 3, 4).w, K({1}, 2L).w, K({1}, 2, 3).w); }
