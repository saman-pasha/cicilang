#include <stdio.h>
struct H { int *p; };
void computed(struct H *h) { int x = 3; int **slot = &h->p; *slot = &x; }
int main(void) { struct H h = {0}; computed(&h); printf("%d\n", h.p != 0); return 0; }
