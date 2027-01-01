// what the elements of an own array hold over the calls that are handed the array
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec;
static void show(rec *p, int n) { for (rec *q = p; n--; q++) printf("%d%s ", q->k, q->name ? q->name : "-"); }
static void look(const rec *p, int n) { while (n--) printf("%d ", p[n].k); }
static void clear(rec *p, int n) { for (int i = 0; i < n; i++) { free(p[i].name); p[i].name = NULL; } }
int main(void) { own rec *r = calloc(3, sizeof(rec)); if (!r) return 1; r[1].name = strdup("x"); r[2].name = strdup("y"); show(r, 3); look(r + 1, 2); show(&r[1], 1); free(r[1].name); free(r[2].name); free(r);
  own rec *s = calloc(3, sizeof(rec)); if (!s) return 1; s[1].name = strdup("x"); show(s, 3); clear(s, 3); show(s, 1); free(s); rec *t = NULL; look(t, 0); return 0; }
