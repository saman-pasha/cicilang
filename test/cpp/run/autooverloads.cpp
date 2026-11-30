// An auto of a call of an overloaded name (1.6.71): each call's overload gives the type, where the reader took one overload's
// result for every call of the name and refused `int *p = q;'
#include <cstdio>
long *mk() { static long v = 5; return &v; }
int *mk(int) { static int w = 7; return &w; }
int main() { auto q = mk(1); int *p = q; auto r = mk(); long *s = r; std::printf("%d %ld\n", *p, *s); return 0; }
