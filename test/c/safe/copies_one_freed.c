/* TWO COPIES OF AN OUTER SCOPE, ONE READ AFTER THE OTHER'S FREE (1.6.126): the first copy holds the memory, the second is
   its copy, and a free of either ends both */
#include <stdlib.h>
int main(void) { char *p, *r; { char *q = malloc(4); if (!q) return 1; q[0] = 1; p = q; r = q; } free(r); return p[0]; }
