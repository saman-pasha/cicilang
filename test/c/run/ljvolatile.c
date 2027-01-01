/* ljvolatile.c -- a volatile pointer across a longjmp (1.6.126), built as C and as C++. C17 7.13.2.1/3: after the jump the
   objects of the setjmp's function keep their values, but the non-volatile automatic ones changed since the setjmp. So
   a volatile pointer holds at the second return what it held at the jump, and the handler frees it -- the cleanup idiom
   of a jump's handler. The safe part walked the second return from the state that the setjmp saw, where the pointer
   held nothing, and refused the memory that the jump left (lj_volatile.c, lj_volatile_held.c, lj_volatile_typedef.c
   until 1.6.126). */
#include <setjmp.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static jmp_buf env;
typedef char *volatile vptr;

static void work(int c) { if (c) longjmp(env, 1); }

/* given memory after the setjmp, freed by the handler or at the end */
static int after(int jump) {
    char *volatile buf = NULL;
    if (setjmp(env) != 0) { free(buf); return 1; }
    buf = (char *)malloc(10);
    if (buf) strcpy(buf, "after");
    work(jump);
    free(buf);
    return 0;
}

/* holds memory at the setjmp, freed and given new memory before the jump */
static int held(void) {
    char *volatile p = (char *)malloc(4);
    if (setjmp(env)) { free(p); return 2; }
    free(p);
    p = (char *)malloc(4);
    longjmp(env, 1);
}

/* the qualifier through a typedef, the value tested the other way */
static int typed(int jump) {
    vptr p = NULL;
    if (setjmp(env) == 0) {
        p = (char *)malloc(8);
        work(jump);
        free(p);
        return 0;
    } else {
        free(p);
        return 3;
    }
}

/* two jumps, one with memory in hand and one with none */
static int twice(int k) {
    char *volatile q = NULL;
    if (!setjmp(env)) {
        if (k == 1) work(1);                            /* q holds nothing here */
        q = (char *)malloc(4);
        if (k == 2) work(1);                            /* q holds memory here */
        free(q);
        return 0;
    }
    free(q);                                            /* a null or the memory */
    return 4;
}

int main(void) {
    printf("%d %d\n", after(0), after(1));
    printf("%d\n", held());
    printf("%d %d\n", typed(0), typed(1));
    printf("%d %d %d\n", twice(0), twice(1), twice(2));
    return 0;
}
