/* a branch that the setjmp did not run on: the jump there leaves the function, with p live */
#include <setjmp.h>
#include <stdlib.h>
static jmp_buf env;
static void f(int k) { char *p = malloc(4); if (!p) return; if (k) { if (setjmp(env)) { free(p); return; } } longjmp(env, 1); }
int main(void) { if (setjmp(env)) return 0; f(0); return 1; }
