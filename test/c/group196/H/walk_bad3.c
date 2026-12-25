#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec; typedef struct { own rec *v; int n; } arr;
static void clear(rec *p, int n) { for (; n; n--, p++) { free(p->name); p->name = NULL; } }
int main(void) { rec r = {NULL, 1}; r.name = strdup("x"); const char *b = r.name; clear(&r, 1); if (b) puts(b); free(r.name); return 0; }
