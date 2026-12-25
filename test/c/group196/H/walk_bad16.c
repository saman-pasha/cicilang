#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec;
static void first(rec *p, int n) { free(p->name); p->name = NULL; rec *q; q = p + n; q->name = strdup("x"); }
int main(void) { rec r = {NULL, 1}; first(&r, 0); return 0; }
