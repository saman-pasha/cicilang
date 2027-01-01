#include <stdio.h>
int x, arr[3]; void take(bool b) { printf("%d", b); } bool ret(void) { return arr; } bool ret2(void) { return &x; } struct B { bool b; int k; }; void fn(void) { }
bool gb = fn, gb2 = "s"; struct B gs = { true, 1 }; int *pp = &x;
int main(void) { bool a = &x, b = "s", c = arr, d = fn, e = &arr[1], f = pp; struct B s = { false, 2 }; a = arr; take(arr); take(&x); take(pp); s.b = &s; printf("%d%d%d%d%d%d%d%d%d%d%d%d\n", a, b, c, d, e, f, s.b, ret(), ret2(), gb, gb2, gs.b); return 0; }
