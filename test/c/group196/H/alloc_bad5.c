/* a copy of the pointer read after the block may have moved */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
static int grow(char **buf, size_t n) { char *q = realloc(*buf, n); if (!q) return -1; *buf = q; return 0; }
int main(void) { char *p = NULL; if (grow(&p, 4)) return 1; p[0] = 65; char *o = p; if (grow(&p, 4000)) { free(p); return 1; } printf("%%c\n", o[0]); free(p); return 0; }
