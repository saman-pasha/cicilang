extern "C" int printf(const char *, ...);
struct A { int a = 1; int fa() { return a; } }; struct B { int b = 2; int f() { return b; } virtual int v() { return b + 10; } }; struct C : A, B { int c = 3; };
int (C::*g)() = &C::f;
int (C::*gv)() = &C::v;
int C::*gd = &C::b;
int (C::*const tab[])() = {&C::fa, &C::f, &C::v};
struct Row { const char *n; int C::*m; int (C::*h)(); };
static const Row rows[] = {{"a", &C::a, &C::fa}, {"b", &C::b, &C::f}, {"c", &C::c, &C::v}};
int main() {
  C x;
  printf("%d %d %d\n", (x.*g)(), (x.*gv)(), x.*gd);
  for (auto t : tab) printf("%d ", (x.*t)());
  for (auto &r : rows) printf("%s=%d,%d ", r.n, x.*r.m, (x.*r.h)());
  static int (C::*sl)() = &C::f; static int C::*sd = &C::b;
  printf("\n%d %d\n", (x.*sl)(), x.*sd);
  return 0;
}
