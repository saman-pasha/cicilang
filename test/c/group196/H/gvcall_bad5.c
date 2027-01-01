#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec;
static void set(rec *p, const char *s) { free(p->name); p->name = strdup(s); }
int main(void) { own rec *r = calloc(3, sizeof(rec)); if (!r) return 1; for (int i = 0; i < 3; i++) set(&r[i], "x"); free(r); return 0; }
