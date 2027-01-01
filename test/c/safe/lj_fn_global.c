/* lj_fn_global.c (1.6.17): a file-scope pointer to a function that may longjmp, which another unit may read and
   change: refused at its declaration. A static one that holds the function for good is a call of it (1.6.196) */
#include <setjmp.h>
static jmp_buf env;
static void jump(void) { longjmp(env, 1); }
void (*hook)(void) = jump;
int main(void) { if (setjmp(env)) return 0; hook(); return 1; }
