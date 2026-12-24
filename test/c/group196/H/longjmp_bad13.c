/* a setjmp in a block that has ended, its function not: the second return's road finds what the volatile pointer holds */
#include <setjmp.h>
#include <stdlib.h>
static jmp_buf env;
static void f(int k) { char *volatile q = NULL; { if (setjmp(env)) return; } q = malloc(4); if (k) longjmp(env, 1); free(q); }
int main(void) { f(1); return 0; }
