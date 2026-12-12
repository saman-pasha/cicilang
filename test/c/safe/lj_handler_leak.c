/* A JUMP'S HANDLER THAT DOES NOT FREE WHAT THE JUMP LEFT (1.6.126): the volatile pointer holds at the second return what it
   held at the jump, and the handler returns with it */
#include <setjmp.h>
#include <stdlib.h>
static jmp_buf env;
static void work(int c) { if (c) longjmp(env, 1); }
int main(void) { char *volatile buf = NULL; if (setjmp(env) != 0) { return 1; } buf = malloc(10); work(1); free(buf); return 0; }
