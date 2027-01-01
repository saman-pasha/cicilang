#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec;
static void set(rec *p, const char *s) { free(p->name); p->name = strdup(s); }
static void clr(rec *p) { free(p->name); p->name = NULL; }
int main(void) { own rec *r = calloc(3, sizeof(rec)); if (!r) return 1; set(&r[1], "x"); set(&r[2], "y"); clr(&r[2]); free(r); return 0; }
