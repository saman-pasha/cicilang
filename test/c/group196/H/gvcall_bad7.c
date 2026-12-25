#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec;
static void set(rec *p, const char *s) { free(p->name); p->name = strdup(s); }
static void put(rec *p) { free(p->name); *p = (rec){strdup("x"), 1}; }
int main(void) { own rec *r = calloc(3, sizeof(rec)); if (!r) return 1; put(&r[1]); free(r); return 0; }
