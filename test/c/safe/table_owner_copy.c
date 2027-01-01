/* a global table's element copied whole: the copy's own field would own what the slot holds still (1.6.128) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct V { own char *data; int n; };
static struct V table[2];
int main(void) { table[0].data = strdup("ab"); struct V v = table[0]; free(v.data); return 0; }
