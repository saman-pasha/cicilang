// a borrow of an own array of static storage, read after a call of a function of the unit that calls another unit's:
// refused (1.6.128)
#include <stdio.h>
#include <stdlib.h>
typedef struct thing { int v; } thing;
own thing *slot[2];
void refill(void);
static thing *make(int v) { thing *t = malloc(sizeof *t); t->v = v; return t; }
static void twice(void) { refill(); }
int main(void) {
    slot[0] = make(1);
    thing *b = slot[0];
    twice();
    printf("%d\n", b->v);
    refill();
    thing *c = slot[0];
    printf("%d\n", c->v);
    return 0;
}
