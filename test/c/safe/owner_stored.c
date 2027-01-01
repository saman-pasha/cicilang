#include <stdlib.h>
node { char *name; }
static node g;
int main(void) { own char *s = malloc(4); g.name = s; free(s); return 0; }
