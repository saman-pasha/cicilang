/* ... the frame of the function that calls its parameter */
#include <setjmp.h>
#include <stdlib.h>
static jmp_buf env;
static void hit(int v) { if (v) longjmp(env, 1); }
static void walk(void (*f)(int)) { char *p = malloc(4); if (!p) return; f(1); free(p); }
int main(void) { if (setjmp(env)) return 0; walk(hit); return 1; }
