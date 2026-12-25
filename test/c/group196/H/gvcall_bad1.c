#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; own char *b; int k; } rec;
static void show(rec *p, int n) { for (rec *q = p; n--; q++) printf("%d%s ", q->k, q->name ? q->name : "-"); }
int main(void) { own rec *r = calloc(2, sizeof(rec)); if (!r) return 1; r[1].name = strdup("x"); show(r, 2); free(r); return 0; }
