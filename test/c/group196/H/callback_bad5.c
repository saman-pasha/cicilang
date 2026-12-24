/* ... one call further out */
#include <setjmp.h>
#include <stdlib.h>
static jmp_buf env;
static void hit(int v) { if (v) longjmp(env, 1); }
static void walk(void (*f)(int)) { f(1); }
static void outer(void (*g)(int)) { char *p = malloc(4); if (!p) return; walk(g); free(p); }
int main(void) { if (setjmp(env)) return 0; outer(hit); return 1; }
