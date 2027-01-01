/* a function that jumps run at the program's end */
#include <setjmp.h>
#include <stdlib.h>
static jmp_buf env;
static void hit(void) { longjmp(env, 1); }
int main(void) { if (setjmp(env)) return 0; atexit(hit); return 1; }
