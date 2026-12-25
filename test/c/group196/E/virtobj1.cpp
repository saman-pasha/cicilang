#include <stdio.h>
struct O { int id; O(int i) : id(i) {} virtual int f(int k) { return id + k; } virtual O &next() { ++id; return *this; } virtual O *np() { ++id; return this; } virtual ~O() {} };
int calls; O b(2); O *tab[2] = {&b, &b}; O &pick(int i) { ++calls; return *tab[i]; } O *pp(int i) { ++calls; return tab[i]; }
int main() { int k = pick(1).f(1); printf("%d %d\n", k, calls); k = pp(1)->f(1); printf("%d %d\n", k, calls); int i = 0; k = tab[i++]->f(1); printf("%d %d\n", k, i); k = pick(0).next().next().f(0); printf("%d %d\n", k, calls); k = pp(0)->np()->np()->f(0); printf("%d %d\n", k, calls); O *p = tab[0]; k = (p = &b)->f(1); printf("%d\n", k); }
