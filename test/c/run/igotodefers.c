/* igotodefers.c -- GNU's computed goto beside a defer (1.6.126). A computed goto was refused wherever a defer was pending
   at it or at a label whose address the function takes; only a jump out of a defer's scope or into one is unsafe, since
   the jump cannot run the defers that it leaves nor has it made what it enters. Where the goto and every such label
   stand under the same defers, each runs at its scope's exit as before. */
#include <stdio.h>
#include <stdlib.h>

static int pick(int k) {
    static void *tab[] = { &&one, &&two, &&three };
    int n = 0;
    char *p = malloc(8);
    if (!p) return -1;
    defer(p) { printf("free at %d\n", n); free(p); }     /* pending at the goto and at each label */
    goto *tab[k];
one:
    n = 1; p[0] = 'a';
    return n;
two:
    n = 2; p[0] = 'b';
    goto *tab[2];                                       /* a second jump under the same defer */
three:
    n += 30;
    return n;
}

static int inner(int k) {
    int r = 0;
    for (int i = 0; i < 2; i++) {
        static void *tab[] = { &&even, &&odd };
        defer() { r += 100; }                            /* the loop's block: the goto and its labels are in it */
        goto *tab[(i + k) & 1];
    even:
        r += 1;
        continue;
    odd:
        r += 10;
    }
    return r;
}

int main(void) {
    printf("%d\n", pick(0));
    printf("%d\n", pick(1));
    printf("%d\n", pick(2));
    printf("%d %d\n", inner(0), inner(1));
    return 0;
}
