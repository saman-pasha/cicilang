#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; own char *b; int k; } rec;
static void drop(rec *p, int n) { for (int i = 0; i < n; i++) { free(p[i].b); p[i].b = NULL; } }
int main(void) { own rec *r = calloc(2, sizeof(rec)); if (!r) return 1; r[1].name = strdup("x"); r[1].b = strdup("y"); drop(r, 2); free(r); return 0; }
