#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct buf { own char *data; int n; };
static struct buf g[2];
static void eat(struct buf b) { puts(b.data); free(b.data); }
int main(void) { g[1].data = strdup("a"); eat(g[1]); g[1].data = strdup("b"); return 0; }
