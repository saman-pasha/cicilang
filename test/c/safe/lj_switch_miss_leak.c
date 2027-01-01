/* lj_switch_miss_leak.c (1.6.129): a switch over a setjmp's value with a `case 0' alone -- a jump's value takes no label,
   so the code after the switch is a jump's return, where the volatile pointer holds what it held at the jump: new
   memory, which this return leaves */
#include <setjmp.h>
#include <stdlib.h>
static jmp_buf env;
static void work(int c) { if (c) longjmp(env, c); }
static int only(int jump) {
    char *volatile p = NULL;
    switch (setjmp(env)) {
    case 0:
        p = (char *)malloc(4);
        work(jump);
        free(p);
        return 0;
    }
    return 1;
}
int main(void) { return only(1) - 1; }
