/* A RELEASER THAT LEAVES NEW MEMORY (1.6.126): `free(*p); *p = malloc(2);' hands the caller a block to give back, and
   the caller that does not is refused */
#include <stdlib.h>
static void keep(char **p) { free(*p); *p = malloc(2); }
int main(void) { char *s = malloc(8); if (!s) return 1; keep(&s); return 0; }
