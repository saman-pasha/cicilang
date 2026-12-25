#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec; typedef struct { own rec *v; int n; } arr;
static void last(rec *p, int n) { free(p[0].name); p[0].name = NULL; p += n; p[-1].name = strdup("x"); }
int main(void) { rec r = {NULL, 1}; last(&r, 1); return 0; }
