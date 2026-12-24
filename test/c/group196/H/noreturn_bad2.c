#include <stdlib.h>
static void f(int c) { static void *t[] = { &&a, &&b }; goto *t[c & 1]; a: exit(1); b: ; }
int main(void) { char *p = malloc(4); if (!p) return 1; p[0] = 1; f(1); return 0; }
