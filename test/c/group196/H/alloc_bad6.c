/* a grown block that is not stored back */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
static int grow(char **buf, size_t n) { char *q = realloc(*buf, n); if (!q) return -1; return 0; }
int main(void) { char *p = malloc(1); if (!p) return 1; if (grow(&p, 4)) { free(p); return 1; } free(p); return 0; }
