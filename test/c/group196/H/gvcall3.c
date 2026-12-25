// the slots of an own array's elements that a test asks: empty on one road, holding memory on the other
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec;
static void clr(rec *p, int n) { for (int i = 0; i < n; i++) { free(p[i].name); p[i].name = NULL; } }
static int once(void) { own rec *r = calloc(3, sizeof(rec)); if (!r) return 1; clr(r, 3); if (r[1].name) puts(r[1].name); if (!r[2].name) puts("none"); free(r); return 0; }
static int both(void) { own rec *r = calloc(3, sizeof(rec)); if (!r) return 1; r[0].name = strdup("a"); clr(r, 1); r[0].name = strdup("b"); if (r[1].name && r[1].k) puts(r[1].name); if (r[0].k || r[1].name) puts("x"); while (r[1].name && r[1].k) r[1].k--; free(r[0].name); free(r); return 0; }
static int lazy(void) { own rec *r = calloc(3, sizeof(rec)); if (!r) return 1; clr(r, 3); for (int i = 0; i < 3; i++) if (!r[i].name) r[i].name = strdup("l"); for (int i = 0; i < 3; i++) if (r[i].name) printf("%s ", r[i].name); clr(r, 3); free(r); return 0; }
static int early(void) { own rec *r = calloc(3, sizeof(rec)); if (!r) return 1; clr(r, 3); r[1].name = strdup("e"); if (!r[1].name) { free(r); return 1; } puts(r[1].name); free(r[1].name); printf("%s\n", r[2].name ? r[2].name : "-"); while (r[2].name) { free(r[2].name); r[2].name = NULL; } free(r); return 0; }
int main(void) { return once() + both() + lazy() + early(); }
