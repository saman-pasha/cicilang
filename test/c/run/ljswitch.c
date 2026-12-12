/* ljswitch.c -- a switch over a setjmp's value (1.6.129), built as C and as C++. C17 7.13.1.1/4 allows a setjmp as the
   controlling expression of a selection statement: `case 0' is the first return, each other label a jump's return,
   where a volatile pointer holds what it held at the jump (1.6.126). The safe part joined the two returns on every
   road of a switch, so the first road freed what the setjmp saw and the handler's free was refused. */
#include <setjmp.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static jmp_buf env;

static void work(int c) { if (c) longjmp(env, c); }

/* given memory on the first road, freed by the handlers or at its end */
static int after(int jump) {
    char *volatile buf = NULL;
    switch (setjmp(env)) {
    case 0:
        buf = (char *)malloc(10);
        if (buf) strcpy(buf, "after");
        work(jump);
        free(buf);
        return 0;
    case 1:
        free(buf);
        return 1;
    default:
        free(buf);
        return 9;
    }
}

/* no default: a jump's value that no label takes leaves the switch, and the code after it frees */
static int falls(int jump) {
    char *volatile p = NULL;
    int r = 0;
    switch (setjmp(env)) {
    case 0:
        p = (char *)malloc(4);
        work(jump);
        break;
    case 2:
        r = 2;
        break;
    }
    free(p);
    return r;
}

int main(void) {
    printf("%d %d %d\n", after(0), after(1), after(5));
    printf("%d %d %d\n", falls(0), falls(2), falls(3));
    return 0;
}
