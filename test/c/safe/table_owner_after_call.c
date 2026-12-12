/* a borrow of a global table's own field, read after a call of a function that stores into the table (1.6.128) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct V { own char *data; int n; };
static struct V table[2];
static void fill(int i, const char *t) { table[i].data = strdup(t); }
int main(void) { table[1].data = strdup("ab"); const char *q = table[1].data; fill(0, "x"); puts(q); return 0; }
