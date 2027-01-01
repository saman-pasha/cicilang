/* A BORROW HANDED TO A CALL THAT MAY REPLACE ITS OWNER, THROUGH TWO POINTERS (1.6.128; the record of 0.303): bp[0] is b, and &bp[0] hands what bp hands */
#include <stdio.h>
#include <stdlib.h>
typedef struct buf { own int *data; int len; } buf;
static int growb(buf *b, const int *p) {
    b->data = realloc(b->data, 4096 * sizeof(int));
    if (!b->data) abort();
    return *p;
}
int main(void) {
    buf b = { 0, 1 };
    b.data = malloc(8);
    if (!b.data) return 1;
    b.data[0] = 7;
    buf *bp = &b;
    buf **pp = &bp;
    int r = growb(&bp[0], &bp[0].data[0]);
    free(b.data);
    return r - 7;
}
