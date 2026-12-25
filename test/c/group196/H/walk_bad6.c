#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec; typedef struct { own rec *v; int n; } arr;
static void deep(rec *p) { rec *q = p + 1, *s; s = q - 1; free(s->name); s->name = NULL; }
int main(void) { rec r = {NULL, 1}; r.name = strdup("x"); const char *b = r.name; deep(&r); if (b) puts(b); free(r.name); return 0; }
