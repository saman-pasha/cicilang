/* a grown block lost where the second call failed */
#include <stdio.h>
#include <stdlib.h>
static int grow(char **buf, size_t n) { char *q = realloc(*buf, n); if (!q) return -1; *buf = q; return 0; }
int main(void) { char *p = NULL; if (grow(&p, 4)) return 1; p[0] = 65; if (grow(&p, 8)) return 1; printf("%c\n", p[0]); free(p); return 0; }
