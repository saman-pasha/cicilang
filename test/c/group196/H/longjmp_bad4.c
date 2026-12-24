/* a callee that sets its caller's global buffer again leaves it at its ended frame: the caller's later jump is undefined */
#include <setjmp.h>
#include <stdio.h>
#include <stdlib.h>
static jmp_buf env;
static int n;
static void step(void) { if (setjmp(env)) { puts("step's dead frame"); fflush(stdout); exit(7); } }
int main(void) {
    if (setjmp(env)) { puts("main"); return 0; }
    step();
    if (n == 0) longjmp(env, 1);
    return 1;
}
