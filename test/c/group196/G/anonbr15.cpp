// a pointer in an anonymous struct's braces and an item after them, at file scope, one in another (1.6.196)
#include <cstdio>
char ck[3] = "xy"; int ci = 5;
struct A { int a; struct { int b; char *k; }; int d; };
struct B { int a; struct { int b; struct { char *k; }; }; int d; };
struct C { int a; struct { int b; int *c; struct { char *k; }; }; const char *d; };
A a = { 1, { 2, ck }, 4 }; B b = { 1, { 2, { ck } }, 4 }; C c = { 1, { 2, &ci, { ck } }, ck };
int f(C r) { return *r.c + r.a + r.b; }
int main() { std::printf("%d %d %d %s\n", a.a, a.b, a.d, a.k); std::printf("%d %d %d %s\n", b.a, b.b, b.d, b.k); std::printf("%d %d %d %s %s\n", c.a, c.b, *c.c, c.k, c.d);
  std::printf("%d %d\n", f({ 1, { 2, &ci }, ck }), f(C{ 1, { 2, &ci, { ck } }, ck })); }
