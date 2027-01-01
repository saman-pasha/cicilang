/* an own field of a global table's element is its slot's: a plain copy of it is a borrow, which a free does not take (1.6.128) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct V { own char *data; int n; };
static struct V table[2];
int main(void) { table[0].data = strdup("ab"); char *q = table[0].data; puts(q); free(q); return 0; }
