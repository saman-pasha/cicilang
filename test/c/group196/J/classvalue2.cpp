// ... and the conversion functions that take one there
#include <stdio.h>
struct Ki { int v; operator int() { return v; } }; struct Kp { int *p; operator int *() { return p; } }; struct Kb { bool b; explicit operator bool() { return b; } }; struct Kd { double d; operator double() const { return d; } };
int main() { int x = 1; Ki i = {0}, j = {2}; Kp p = {&x}, q = {nullptr}; Kb a = {true}, b = {false}; Kd d = {0.5}, z = {0.0};
  printf("%d %d %d %d ", i ? 1 : 0, j ? 1 : 0, !i, !j); printf("%d %d %d %d ", p ? 1 : 0, q ? 1 : 0, !p, !q); printf("%d %d %d %d ", a ? 1 : 0, b ? 1 : 0, !a, !b); printf("%d %d %d\n", d ? 1 : 0, !z, d && z);
  if (i) printf("no "); if (j && p) printf("yes "); while (i || q) break; for (; j; j.v--) printf("%d ", j.v); do printf("once "); while (q); switch (j) { case 0: printf("zero\n"); break; default: printf("other\n"); }
  bool b1 = j, b2 = p, b3(a), b4 = d, b5{a}; printf("%d %d %d %d %d\n", b1, b2, b3, b4, b5); return 0; }
