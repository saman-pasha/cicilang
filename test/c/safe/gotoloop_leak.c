/* gotoloop_leak.c (1.6.103): a loop that only a goto enters, whose body breaks with new memory in hand: the walk from the
   goto's edge finds it, where the loop was `not_checked' */
#include <stdlib.h>
int main(int argc, char **argv) {
    int c = argc + 2, n = 0;
    (void)argv;
    goto in;
    while (c) { in: { char *q = malloc(4); if (!q) break; if (c == 2) break; free(q); } n++; c--; }
    return n;
}
