#include <stdio.h>
struct O { int id; O(int i) : id(i) {} virtual int f(int k) { return id + k; } int g(int k) { return id - k; } virtual O &n() { ++id; return *this; } virtual ~O() {} }; struct P : O { using O::O; int f(int k) override { return id * k; } };
int calls; O a(1); P b(2); O *tab[2] = {&a, &b}; O &pick(int i) { ++calls; return *tab[i]; } O *pp(int i) { ++calls; return tab[i]; }
int main() { int (O::*pm)(int) = &O::f; int (O::*pg)(int) = &O::g; O &(O::*pn)() = &O::n; int k = (pick(1).*pm)(5); printf("%d %d\n", k, calls); k = (pp(1)->*pm)(6); printf("%d %d\n", k, calls); k = (pick(0).*pg)(5); printf("%d %d\n", k, calls); k = ((pick(1).*pn)().*pn)().id; printf("%d %d\n", k, calls); int i = 0; k = (tab[i++]->*pm)(3); printf("%d %d\n", k, i); }
