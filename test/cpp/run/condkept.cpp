// what the condition rules of 1.6.78 keep in C++: a while's, a for's and a switch's condition declaration, the first two
// made and tested in each pass, a switch's init-statement, a name declared again in an inner block of a condition's body,
// a member's auto result deduced alike from each return, an abstract class through a reference and a pointer, and a
// function declared and defined with one result, and a declaration whose parameter is of an abstract class type
#include <cstdio>
int n = 3;
int f() { return n--; }
int m = 2;
int g() { return m--; }
struct A { virtual int v() const = 0; virtual ~A() {} };
struct B : A { int v() const override { return 7; } };
static int byref(const A &a) { return a.v(); }
static int byptr(A *p) { return p->v(); }
void later(A a);
struct S { auto pick(int x) { if (x) return x * 2; return x + 1; } };
int twice(int);
int twice(int a) { return a * 2; }
int main() {
  int c = 0, k = 0;
  while (int x = f()) { c += x; if (++k > 10) break; }
  int d = 0;
  for (int i = 0; int y = g(); i++) { { int y = 100; (void)y; } d += y * 10 + i; }
  int e = 0;
  switch (int z = c + d) { case 0: e = -1; break; default: e = z; }
  switch (int w = 4; w) { default: e += w; }
  B b;
  S s;
  std::printf("%d %d %d %d\n", c, k, d, e);
  std::printf("%d %d %d %d %d\n", byref(b), byptr(&b), s.pick(3), s.pick(0), twice(4));
  return 0;
}
