#include <stdio.h>
struct O { int id; O(int i) : id(i) {} O &m() { ++id; return *this; } virtual O &n() { ++id; return *this; } virtual ~O() {} }; struct S { int id = 1; S &m() { ++id; return *this; } };
int calls; O b(2); O &pick() { ++calls; return b; } S s; S &ps() { ++calls; return s; }
int main() { O &(O::*pn)() = &O::n; O &(O::*pm)() = &O::m; S &(S::*sm)() = &S::m; int k = (pick().*pn)().id; printf("%d %d\n", k, calls); k = (pick().*pm)().id; printf("%d %d\n", k, calls); k = (ps().*sm)().id; printf("%d %d\n", k, calls); k = pick().n().id; printf("%d %d\n", k, calls); k = ((ps().*sm)().*sm)().id; printf("%d %d\n", k, calls); k = ((b.*pn)().*pn)().id; printf("%d\n", k); O &r = (b.*pn)(); r.id = 50; printf("%d\n", b.id); (b.*pn)().id = 60; printf("%d\n", b.id); }
