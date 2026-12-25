#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec; typedef struct { own rec *v; int n; } arr;
static void first(rec *p, int n) { rec *q = p; free(p->name); p->name = NULL; while (n--) q++; q[-1].name = strdup("x"); }
int main(void) { rec r = {NULL, 1}; first(&r, 1); return 0; }
