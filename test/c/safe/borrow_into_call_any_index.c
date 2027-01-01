#include <stdio.h>
#include <stdlib.h>
typedef struct buf { own int *data; int len; } buf;
static int growb(buf *b, const int *p) { b->data = realloc(b->data, 4096 * sizeof(int)); if (!b->data) abort(); return *p; }
int main(int argc, char **argv) {
    (void)argv; buf b = { 0, 1 }; b.data = malloc(8); if (!b.data) return 1; b.data[0] = 7;
    buf *bp = &b; int i = argc - 1;
    int r = growb(&bp[i], &bp[i].data[0]);
    free(b.data); return r - 7;
}
