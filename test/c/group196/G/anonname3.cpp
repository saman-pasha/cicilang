extern "C" int printf(const char *, ...);
#include <stdlib.h>
typedef struct { int q; long r; } UU; int f(div_t) { return 1; } int f(UU) { return 2; } int f(ldiv_t) { return 3; }
int main() { div_t t; UU u; ldiv_t l; printf("%d %d %d\n", f(t), f(u), f(l)); }
