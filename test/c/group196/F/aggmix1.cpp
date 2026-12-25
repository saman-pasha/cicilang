extern "C" int printf(const char *, ...);
struct B { int v; B(int k) : v(k) { printf("B%d ", k); } B(const B &o) : v(o.v) { printf("c%d ", v); } ~B() { printf("~%d ", v); } };
struct A { B b; int n = 7; };
struct Z { int a, b, c; };
struct R { int x; }; struct Cv { int k; operator R() const { return R{k * 2}; } }; struct Q { R r; int t; };
A g1[] = {{.b = B(1), .n = 2}, {.b = 3}}; A g2 = {.b = 4, .n = 5}; B g3[2] = {6, 7};
Z ze[] = {1, 2, 3, 4, 5};
int main() { printf("\n%d %d %d %d\n", g1[0].b.v, g1[0].n, g1[1].n, g2.b.v); Cv c{4}; Q q = {c, 5}; Q q2[2] = {{c, 1}, {R{9}, 2}}; printf("%d %d %d %d\n", q.r.x, q.t, q2[0].r.x, q2[1].r.x);
  Z zl[] = {1, 2, 3, 4, 5}; printf("%d %d\n", (int) (sizeof zl / sizeof *zl), zl[1].b); A al[] = {1, 2, 3}; printf("%d %d\n", (int) (sizeof al / sizeof *al), al[1].n);
  A *p = new A[2]{{1, 2}, {3}}; printf("%d %d\n", p[1].b.v, p[1].n); delete[] p; A *p2 = new A[3]{{.b = 8}, {9, 1}, {2}}; printf("%d\n", p2[2].n); delete[] p2; printf("%d\n", (int) (sizeof ze / sizeof *ze)); return 0; }
