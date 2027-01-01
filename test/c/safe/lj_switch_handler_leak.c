/* lj_switch_handler_leak.c (1.6.129): a switch over a setjmp's value -- the label of a jump's return holds what the
   volatile pointer held at the jump, new memory, and this handler frees nothing */
#include <setjmp.h>
#include <stdlib.h>
static jmp_buf env;
static void work(int c) { if (c) longjmp(env, c); }
static int after(int jump) {
    char *volatile buf = NULL;
    switch (setjmp(env)) {
    case 0:
        buf = (char *)malloc(10);
        work(jump);
        free(buf);
        return 0;
    default:
        return 1;
    }
}
int main(void) { return after(1) - 1; }
