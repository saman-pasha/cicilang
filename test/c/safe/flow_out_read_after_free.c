/* an out-parameter's pointer holds a place in the argument: a read after the argument's free (1.6.127) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static int parse(const char *s, const char **end) { int v = 0; while (*s >= '0' && *s <= '9') v = v * 10 + (*s++ - '0'); *end = s; return v; }
int main(void) { char *m = strdup("12ab"); if (!m) return 1; const char *rest; int v = parse(m, &rest); free(m); printf("%d %s\n", v, rest); return 0; }
