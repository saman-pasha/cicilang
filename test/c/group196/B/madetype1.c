#include <stddef.h>
struct S { int a; } s;
int *d1(int *a, int *b) { int *p = a - b; p = a - b; return a - b; }
void t(int *); 
void d2(int *a, int *b) { t(a - b); s = a - b; if ((a - b) == a) ; }
long d3(int *a, int *b) { return (a - b) + s; }
long d4(int *a, int *b) { return s - (a - b); }
long d5(int *a, int *b) { return *(a - b); }
long d6(int *a, int *b) { return (a - b)->x + (a - b).x + (a - b)(3) + (a - b)[a]; }
long d7(ptrdiff_t p) { return p + s; }
double d8(int *a, int *b) { return !(a - b) + ~(a - b) + (a - b) % 2.0; }
long d9(int *a, int *b) { return (long)(a - b) + s; }
long e1(int *a, int *b) { return (a - b) * 2 + s; }
long e2(int *a, int *b) { return sizeof(int) + s; }
long e3(int *a, int *b) { return _Alignof(int) + s; }
long e4(int *a, int *b) { return offsetof(struct S, a) + s; }
int *e5(int *a, int *b) { return sizeof(int) - a; }
