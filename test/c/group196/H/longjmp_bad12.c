/* two pointers that may be one: the buffer set through u may be t's */
#include <setjmp.h>
#include <stdlib.h>
struct t { jmp_buf e; };
static int f(struct t *t, struct t *u) { char *p = malloc(4); if (!p) return 1; if (setjmp(t->e)) { free(p); return 0; } free(p); if (setjmp(u->e)) return 2; longjmp(t->e, 1); }
int main(void) { struct t x; return f(&x, &x); }
