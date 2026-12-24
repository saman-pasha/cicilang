#include <stdlib.h>
static void set(void (**f)(int)) { *f = 0; }
int main(void) { void (*f)(int) = exit; set(&f); char *p = malloc(4); if (!p) return 1; p[0] = 1; f(3); return 0; }
