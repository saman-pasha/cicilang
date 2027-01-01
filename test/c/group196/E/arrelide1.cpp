extern "C" int printf(const char *, ...);
struct Q { int id; ~Q() { printf("~%d ", id); } }; typedef Q Q2[2];
struct P { int a, b; ~P() { printf("~%d,%d ", a, b); } };
struct H { Q q[2]; int n; };
int main() {
  Q2 a{3, 4}; Q b[2] = {5, 6}; P c[2] = {1, 2, 3, 4}; P d[] = {7, 8, 9}; H h{1, 2, 3}; H k{{1, 2}, 4};
  printf("%d %d %d %d %d %d %d %d %d\n", a[1].id, b[0].id, c[1].a, (int)(sizeof d / sizeof *d), d[1].b, h.q[1].id, h.n, k.q[1].id, k.n);
  Q e[2][2] = {1, 2, 3, 4}; printf("%d\n", e[1][0].id); static Q s[2] = {8, 9}; printf("%d\n", s[1].id); Q *p = new Q[2]{1, 2}; printf("%d\n", p[1].id); delete[] p;
}
