#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec;
int main(void) { rec r = {NULL, 1}, s = {NULL, 2}; int n = asprintf(&r.name, "%d", 1); if (asprintf(&s.name, "a") < 0) return 1; if (n < 0) return 1; free(s.name); free(r.name); return 0; }
