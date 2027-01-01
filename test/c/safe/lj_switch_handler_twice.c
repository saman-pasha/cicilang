/* lj_switch_handler_twice.c (1.6.129): a switch over a setjmp's value -- `case 0' is the first return's road, where the
   pointer holds what the setjmp saw: the memory that it had then, freed there and freed again */
#include <setjmp.h>
#include <stdlib.h>
static jmp_buf env;
static void work(int c) { if (c) longjmp(env, c); }
static int held(int jump) {
    char *volatile p = (char *)malloc(4);
    switch (setjmp(env)) {
    case 0:
        free(p);
        work(jump);
        free(p);
        return 0;
    default:
        return 1;
    }
}
int main(void) { return held(0); }
