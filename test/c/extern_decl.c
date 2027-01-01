// a borrow of an own array of external linkage read after a call of a C library function that the program declares
// itself, with no header: the name is the library's, which names none of the program's objects: taken (1.6.128; the
// driver gate)
#include <stdio.h>
#include <stdlib.h>
unsigned long strlen(const char *);
typedef struct thing { int v; } thing;
own thing *slot[2];
static thing *make(int v) { thing *t = malloc(sizeof *t); t->v = v; return t; }
int main(void) {
    slot[0] = make(1);
    thing *b = slot[0];
    (void)strlen("abc");
    printf("%d\n", b->v);
    return 0;
}
