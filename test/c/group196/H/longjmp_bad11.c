/* the first return's road of a kept value, whose jump finds the memory that the second must free */
#include <setjmp.h>
#include <stdlib.h>
static jmp_buf env;
int main(void) { char *volatile p = NULL; int r = setjmp(env); if (r == 1) { free(p); return 0; } p = malloc(4); if (r == 0) longjmp(env, 2); free(p); return 1; }
