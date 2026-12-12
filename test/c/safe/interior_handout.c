/* NEW MEMORY HANDED OUT OF ITS BLOCK TO A POINTER INTO IT (1.6.126): `p = q + 1' took the memory at the block's end, and
   `free(p)' after it stopped the run in free; the outer pointer is no copy, and the block's pointer ends unconsumed */
#include <stdlib.h>
int main(void) { char *p; { char *q = malloc(4); if (!q) return 1; p = q + 1; } free(p); return 0; }
