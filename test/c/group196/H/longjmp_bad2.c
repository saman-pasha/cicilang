/* a local buffer that hides a global one of its name is the global to the callee's jump */
#include <setjmp.h>
#include <stdio.h>
#include <stdlib.h>
static jmp_buf env;
static void raise1(void) { longjmp(env, 1); }
static void inner(void) {
    jmp_buf env;                       /* another buffer */
    char *p = malloc(4);
    if (!p) return;
    if (setjmp(env)) { puts("inner"); free(p); return; }
    raise1();                          /* leaves inner for main's setjmp: p leaks */
    free(p);
}
int main(void) {
    if (setjmp(env)) { puts("main"); return 0; }
    inner();
    return 1;
}
