#include <stdio.h>
char b[4] = "abc"; int g(int x) { return x + 1; }
struct X { char *a[2]; int k; }; struct X x = {b, b}; struct Y { int (*f[1])(int); }; struct Y y = {g}; struct Z { struct Y y; int k; }; struct Z z = {g};
int main(void) { struct X lx = {b, b + 1}; struct X l2 = {b, b}; struct Y ly = {g}; static struct X sx = {b, b}; struct Z lz = {g};
 printf("%s %s %d %d %s %s %d %d %s %d %d %d\n", x.a[1], lx.a[1], x.k, y.f[0](3), sx.a[1], sx.a[0], ly.f[0](4), z.y.f[0](5), l2.a[1], l2.k, lz.k, lz.y.f[0](6)); return 0; }
