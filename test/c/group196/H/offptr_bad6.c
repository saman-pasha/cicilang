#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec;
int main(void) { own rec *r = calloc(3, sizeof(rec)); if (!r) return 1; 
rec *q = r + 1; q[0].name = strdup("x"); free(r[0].name); free(r); return 0; }
