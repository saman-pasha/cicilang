#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec;
static void set(rec *p, const char *s) { free(p->name); p->name = strdup(s); }
static void fmt(rec *p, int k) { free(p->name); if (asprintf(&p->name, "%d", k) < 0) p->name = NULL; }
int main(void) { own rec *r = calloc(3, sizeof(rec)); if (!r) return 1; fmt(&r[1], 4); free(r); return 0; }
