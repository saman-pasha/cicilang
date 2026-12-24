/* a pointer to a member of an object borrows the object: the words name the object's first own field, not the member's */
#include <stdio.h>
#include <stdlib.h>
struct buf { own int *data; int n; };
struct holder { own char *name; struct buf v; };
static void growb(struct buf *b, int *from) { b->n = *from; free(b->data); b->data = 0; }
int main(void) {
    struct holder h = {0};
    h.name = (char *)malloc(4); h.v.data = (int *)malloc(16);
    if (!h.name || !h.v.data) { free(h.name); free(h.v.data); return 1; }
    struct buf *pv = &h.v;
    pv->data[0] = 3;
    int *q = &pv->data[0];
    growb(pv, 0 ? 0 : &pv->n);
    printf("%d\n", *q);
    free(h.name); free(h.v.data);
    return 0;
}
