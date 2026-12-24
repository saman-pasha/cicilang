/* a parameter that the callee keeps is called at a time that no call names */
#include <setjmp.h>
#include <stdlib.h>
static jmp_buf env;
static void (*kept)(int);
static void hit(int v) { if (v) longjmp(env, 1); }
static void keep(void (*f)(int)) { kept = f; }
int main(void) { if (setjmp(env)) return 0; keep(hit); if (kept) kept(1); return 1; }
