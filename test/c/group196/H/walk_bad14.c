#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec;
static void wipe(rec *p) { uintptr_t x; x = (uintptr_t)p | 0; rec *q = (rec *)x; free(q->name); q->name = NULL; }
int main(void) { rec r = {NULL, 1}; r.name = strdup("x"); const char *b = r.name; wipe(&r); if (b) puts(b); free(r.name); return 0; }
