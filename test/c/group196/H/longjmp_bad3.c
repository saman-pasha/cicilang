/* a longjmp to a setjmp of a function that has returned (undefined, C17 7.13.2.1/2): taken */
#include <setjmp.h>
#include <stdio.h>
#include <stdlib.h>
static jmp_buf env;
static int n;
static int mark(void) { int k = setjmp(env); return k; }
static int deep(int a) { char b[256]; b[0] = (char)a; return b[0] + n; }
int main(void) {
    int k = mark();
    printf("k %d\n", k); fflush(stdout);
    if (++n > 2) return 0;
    deep(n);
    longjmp(env, n);
}
