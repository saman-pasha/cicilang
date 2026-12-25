/* an assumption over a function that is const or pure, its word at the macro that writes it, and the const member of a struct in a header (1.6.218) */
#include "assume1.h"
struct R { struct B b; int n; };
int g(VALUE v) { ASSUME(k1(v)); ASSUME(k2(v)); ASSUME(k3(v)); ASSUME(k4(v)); return 0; }
int main(void) { struct R r; r.n = 2; return use(3) + r.n - 3; }
