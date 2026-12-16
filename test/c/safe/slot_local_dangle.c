#include <stdio.h>
struct H { int *p; };
void local_computed(void) { struct H h = {0}; { int x = 3; int **slot = &h.p; *slot = &x; } printf("%d\n", *h.p); }
int main(void) { local_computed(); return 0; }
