#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec;
static void last(rec *p, int n) { free(p->name); p->name = strdup("x"); p += n; free(p->name); p->name = NULL; }
int main(void) { own rec *r = calloc(2, sizeof(rec)); if (!r) return 1; last(r, 1); free(r); return 0; }
