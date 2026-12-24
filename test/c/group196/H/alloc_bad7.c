/* an old block kept in a local and never freed */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
static void append(char **out, const char *s) { char *old = *out; char *q = strdup(s); if (!q) exit(1); *out = q; (void)old; }
int main(void) { char *p = strdup("a"); append(&p, "ab"); puts(p); free(p); return 0; }
