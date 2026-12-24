/* a borrow of a static local's own field read after its store */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct buf { own char *data; int n; };
int main(void) { static struct buf b; b.data = strdup("a"); char *p = b.data; b.data = strdup("b"); puts(p); return 0; }
