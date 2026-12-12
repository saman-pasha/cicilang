// a borrow of an own array of external linkage read after calls of the C library, which names none of the program's
// objects: taken (1.6.128; the driver gate)
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct thing { int v; } thing;
own thing *slot[2];
int atoi(const char *);   // the program's own declaration of a library function
static thing *make(int v) { thing *t = malloc(sizeof *t); t->v = v; return t; }
int main(void) {
    slot[0] = make(1);
    thing *b = slot[0];
    puts("x"); (void)strlen("abc"); (void)atoi("3");
    printf("%d\n", b->v);
    return 0;
}
