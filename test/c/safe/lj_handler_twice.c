/* A JUMP'S HANDLER THAT FREES WHAT WAS FREED BEFORE THE JUMP (1.6.126): the volatile pointer is freed at the jump, and the
   handler frees it again */
#include <setjmp.h>
#include <stdlib.h>
static jmp_buf env;
static void work(int c) { if (c) longjmp(env, 1); }
int main(void) { char *volatile buf = malloc(10); if (setjmp(env) != 0) { free(buf); return 1; } free(buf); work(1); return 0; }
