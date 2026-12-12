/* a borrow of a global table's own field, read after a store into the table (1.6.128) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct V { own char *data; int n; };
static struct V table[2];
int main(void) { table[1].data = strdup("ab"); const char *q = table[1].data; table[0].data = strdup("x"); puts(q); return 0; }
