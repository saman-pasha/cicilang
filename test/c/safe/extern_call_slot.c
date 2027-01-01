// a borrow of a global own pointer, read after a call of a function of another unit: refused (1.6.128)
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
own char *g;
void reset(void);
int main(void) {
    g = strdup("ab");
    char *q = g;
    reset();
    puts(q);
    return 0;
}
