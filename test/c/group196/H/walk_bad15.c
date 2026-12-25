#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec;
static void clear(rec *p, int n) { for (int i = 0; i < n; i++) { free(p[i].name); p[i].name = NULL; } }
int main(void) { rec r = {NULL, 1}; r.name = strdup("x"); const char *b = r.name; clear(&r, 1); if (b) puts(b); free(r.name); return 0; }
