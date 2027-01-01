#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec; typedef struct { own rec *v; int n; } arr;
static void set(rec *p) { free(p->name); p->name = strdup("y"); } static void sets(rec *p, rec *e) { while (p != e) set(p++); }
int main(void) { rec r = {NULL, 1}; r.name = strdup("x"); const char *b = r.name; sets(&r, &r + 1); if (b) puts(b); free(r.name); return 0; }
