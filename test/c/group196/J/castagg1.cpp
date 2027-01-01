// C++20's cast of a scalar to an aggregate, and new of one by parentheses (1.6.214)
extern "C" int printf(const char *, ...);
struct S { int a; int b = 4; };
struct P { int x, y; };
int main() {
  int n = 3; S s = (S)n; S t = static_cast<S>(5); S *p = new S(7); P *q = new P(1, 2); P u(8, 9);
  printf("%d %d %d %d %d %d %d %d %d\n", s.a, s.b, t.a, p->a, p->b, q->x, q->y, u.x, u.y);
  delete p; delete q; return 0; }
