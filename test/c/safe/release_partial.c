/* A RELEASER THAT FREES ON ONE ROAD ALONE (1.6.126): what `*p' holds after it is freed or live, which no caller can follow */
#include <stdlib.h>
static void part(char **p, int k) { if (k) free(*p); }
int main(void) { char *s = malloc(8); if (!s) return 1; part(&s, 1); return 0; }
