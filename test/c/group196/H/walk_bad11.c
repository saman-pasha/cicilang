#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; own char *b; int k; } rec;
static void clear(rec *p, int n) { for (rec *q = p; n--; q++) { free(q->name); q->name = NULL; } }
int main(void) { rec r[2] = {{NULL, NULL, 1}, {NULL, NULL, 2}}; r[1].name = strdup("x"); const char *b = r[1].name; clear(r, 2); if (b) puts(b); free(r[1].name); return 0; }
