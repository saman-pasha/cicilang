/* a failure that leaves the memory in the struct */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; }; struct T { own struct S *v; int n; };
static int init(struct T *t, int n) { t->v = calloc((size_t)n, sizeof *t->v); if (!t->v) return -1; if (n > 5) return -1; t->n = n; return 0; } int main(void) { struct T t; if (init(&t, 7) < 0) return 1; free(t.v); return 0; }
