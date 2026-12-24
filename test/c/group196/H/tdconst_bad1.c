#include <stdio.h>
#include <stdlib.h>
struct buf { own int *data; int n; };
typedef struct buf buf;
typedef buf *bufp;
static void growb(bufp b, const int *x) { int *n = realloc(b->data, 64); if (!n) abort(); b->data = n; b->n = *x; }
int main(void) {
    struct buf v = { malloc(8), 2 };
    if (!v.data) return 1;
    v.data[0] = 40;
    growb(&v, &v.data[0]);
    free(v.data);
    return 0;
}
