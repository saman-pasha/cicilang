#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec;
static void rel(rec *p, int n) { for (int i = 0; i < n; i++) { own char *t = move(p[i].name); free(t); } }
int main(void) { own rec *r = calloc(2, sizeof(rec)); if (!r) return 1; r[1].name = strdup("x"); const char *b = r[1].name; rel(r, 2); if (b) puts(b); free(r); return 0; }
