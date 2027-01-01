#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec;
static void second(rec *p) { rec *q; q = p + 1; free(q->name); q->name = NULL; }
int main(void) { own rec *r = calloc(2, sizeof(rec)); if (!r) return 1; r[1].name = strdup("x"); const char *b = r[1].name; second(&r[0]); if (b) puts(b); free(r[1].name); free(r); return 0; }
