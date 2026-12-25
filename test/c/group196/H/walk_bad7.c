#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec; typedef struct { own rec *v; int n; } arr;
static void set(rec *p) { free(p->name); p->name = strdup("y"); } static void sets(rec *p, int i) { set(p + i); }
int main(void) { own rec *r = calloc(2, sizeof(rec)); if (!r) return 1; sets(r, 1); free(r); return 0; }
