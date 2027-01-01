#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec;
static void set(rec *p, const char *s) { free(p->name); p->name = strdup(s); }
int main(void) { own rec *r = calloc(3, sizeof(rec)); if (!r) return 1; rec *q = r + 1; set(q, "x"); free(r[2].name); free(r); return 0; }
