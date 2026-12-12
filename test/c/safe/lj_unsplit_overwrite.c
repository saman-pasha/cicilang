/* A SETJMP WHOSE VALUE NO TEST SPLITS (1.6.126): both returns go on to the same code, and the second finds the memory that
   the jump left where the first gives the pointer new memory */
#include <setjmp.h>
#include <stdlib.h>
static jmp_buf env;
static void work(int c) { if (c) longjmp(env, 1); }
int main(void) { char *volatile buf = NULL; setjmp(env); buf = malloc(10); work(1); free(buf); return 0; }
