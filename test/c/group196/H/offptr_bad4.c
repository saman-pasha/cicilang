#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec;
int main(void) { own rec *r = calloc(3, sizeof(rec)); if (!r) return 1; 
r[1].name = strdup("a"); rec *q = r + 1; char *b = q[0].name; free(r[1].name); r[1].name = NULL; if (b) puts(b); free(r); return 0; }
