/* A RELEASER THAT FREES `*p' TWICE (1.6.126) */
#include <stdlib.h>
static void twice(char **p) { free(*p); free(*p); }
int main(void) { char *s = malloc(8); if (!s) return 1; twice(&s); return 0; }
