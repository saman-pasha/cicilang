/* a result that failure and success share */
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
static int make(char **out, int c) { int rc = -1; char *p = malloc(4); if (!p) goto done; p[0] = 65; *out = p; if (c) goto done; rc = 0; done: return rc; }
int main(void) { char *p; if (make(&p, 1)) return 1; printf("%%c\n", p[0]); free(p); return 0; }
