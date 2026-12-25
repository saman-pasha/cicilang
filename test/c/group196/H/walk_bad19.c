#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec;
static void put(own char *s) { puts(s); free(s); } static void rel(rec *p, int n) { for (rec *q = p; n--; q++) put(move(q->name)); }
int main(void) { own rec *r = calloc(2, sizeof(rec)); if (!r) return 1; r[0].name = strdup("w"); r[1].name = strdup("x"); const char *b = r[1].name; rel(r, 2); if (b) puts(b); free(r); return 0; }
