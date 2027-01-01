/* A RELEASER THAT WRITES THROUGH `*p' AFTER ITS FREE (1.6.126) */
#include <stdlib.h>
static void after(char **p) { free(*p); (*p)[0] = 1; }
int main(void) { char *s = malloc(8); if (!s) return 1; after(&s); return 0; }
