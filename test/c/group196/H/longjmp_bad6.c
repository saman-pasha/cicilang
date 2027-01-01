/* a write in a goto's cycle after the jump: the next pass's jump finds p changed since its setjmp (C17 7.13.2.1/3); taken */
#include <setjmp.h>
#include <stdio.h>
#include <stdlib.h>
static jmp_buf env;
int main(int argc, char **argv) {
    char *p = malloc(4);
    int n = 0;
    if (!p) return 1;
    if (setjmp(env)) { puts("jumped"); free(p); return 0; }
again:
    if (n > 0) longjmp(env, 1);
    n = argc;
    free(p); p = malloc(64);
    goto again;
}
