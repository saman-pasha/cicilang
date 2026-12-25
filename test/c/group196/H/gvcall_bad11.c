#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec;
static void clr(rec *p, int n) { for (int i = 0; i < n; i++) { free(p[i].name); p[i].name = NULL; } }
int main(void) { own rec *r = calloc(3, sizeof(rec)); if (!r) return 1; r[2].name = strdup("y"); clr(r, 3); if (!r[1].name) r[1].name = strdup("x"); free(r); return 0; }
