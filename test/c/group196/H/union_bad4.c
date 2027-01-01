/* overwritten while it holds memory, by another member */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int main(void) { union { own char *s; int n; } x; x.s = strdup("4"); x.n = 3; printf("%d\n", x.n); return 0; }
