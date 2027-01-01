#include <stdlib.h>
node { char *name; }
static node g;
int main(void) { own char *s = malloc(4); char *q = s; g.name = q; free(s); return 0; }
