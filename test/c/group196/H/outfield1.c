// an own field that an allocating function is handed the address of: where the call fails, the field holds nothing
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { own char *name; int k; } rec; struct two { rec a, b; };
static int fmt(rec *p, int k) { free(p->name); if (asprintf(&p->name, "%d", k) < 0) { p->name = NULL; return 0; } p->k = k; return 1; }
static int pair(struct two *t) { if (asprintf(&t->a.name, "a%d", t->a.k) < 0) { t->a.name = NULL; return -1; } int n = asprintf(&t->b.name, "b"); if (n == -1) { t->b.name = NULL; return -1; } return n; }
int main(void) {
  rec r = {NULL, 1}; if (asprintf(&r.name, "%d", 7) < 0) return 1; puts(r.name); if (fmt(&r, 8)) puts(r.name); free(r.name);
  rec s = {NULL, 1}; int n = asprintf(&s.name, "%s", "ab"); if (n < 0) return 1; printf("%s %d\n", s.name, n); free(s.name);
  struct two t = {{NULL, 1}, {NULL, 2}}; int m = 0; if (!t.a.name && !t.b.name) m = pair(&t); printf("%d %s %s\n", m, t.a.name ? t.a.name : "-", t.b.name ? t.b.name : "-"); free(t.a.name); free(t.b.name);
  rec u = {NULL, 1}; size_t c = 0; if (getline(&u.name, &c, stdin) < 0) puts("eof"); free(u.name); return 0;
}
