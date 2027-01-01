// a borrow of an own array of static storage with external linkage, read after a call of a function of another unit,
// which may store into the array: refused (1.6.128)
#include <stdio.h>
#include <stdlib.h>
typedef struct thing { int v; } thing;
own thing *slot[2];
void refill(void);
static thing *make(int v) { thing *t = malloc(sizeof *t); t->v = v; return t; }
int main(void) {
    slot[0] = make(1);
    thing *b = slot[0];
    refill();
    printf("%d\n", b->v);
    return 0;
}
