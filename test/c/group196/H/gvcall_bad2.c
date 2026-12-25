#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; own char *b; int k; } rec;
static void look(const rec *p, int n) { while (n--) printf("%d ", p[n].k); }
int main(void) { own rec *r = calloc(2, sizeof(rec)); if (!r) return 1; r[1].name = strdup("x"); look(&r[1], 1); free(r); return 0; }
