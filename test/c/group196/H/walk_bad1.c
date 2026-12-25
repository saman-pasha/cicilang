#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec; typedef struct { own rec *v; int n; } arr;
static void fill(rec *p, int n) { for (rec *q = p; q != p + n; q++) { free(q->name); q->name = strdup("x"); } }
int main(void) { own rec *r = calloc(2, sizeof(rec)); if (!r) return 1; fill(r, 2); free(r); return 0; }
