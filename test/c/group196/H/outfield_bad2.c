#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec;
int main(void) { rec r = {NULL, 1}; if (asprintf(&r.name, "%d", 1) >= 0) return 1; return 0; }
