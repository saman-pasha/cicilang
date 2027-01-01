/* a borrow of an own element of a static array used after a call through a pointer (0.307): such a call may store
   into every own array of static storage. The pointer holds one of two functions: one that holds one for good is that function (1.6.196) */
#include <stdio.h>
#include <stdlib.h>
typedef struct thing { int v; } thing;
static own thing *make(int v) {
    own thing *t = malloc(sizeof *t);
    if (t) t->v = v;
    return t;
}
static own thing *slot[2];
static void nothing(void) { }
static void refill(void) { slot[0] = make(4); }
int main(int argc, char **argv) {
    void (*fp)(void) = nothing;
    if (argc > 3) fp = refill;
    slot[0] = make(3);
    thing *b = slot[0];
    fp();
    if (b) printf("%d\n", b->v);
    free(slot[0]);
    (void)argv;
    return 0;
}
