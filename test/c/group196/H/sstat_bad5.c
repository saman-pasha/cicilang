/* a global record copied whole */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct buf { own char *data; int n; };
static struct buf g;
int main(void) { g.data = strdup("a"); struct buf u = g; puts(u.data); free(u.data); puts(g.data ? "x" : "y"); return 0; }
