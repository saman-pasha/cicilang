/* the last element taken out of the caller's array, or of a global one, as its count goes down; a number read out of an own array */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct it { int k; own char *str; };
struct vec { own struct it *items; int n, cap; };
struct nums { own int *v; int n; };
static own struct it *st; static int sp;
static struct it pop(struct vec *l) { struct it t = l->items[l->n - 1]; l->n--; return t; }
static struct it pop2(struct vec *l) { struct it t = l->items[--l->n]; return t; }
static struct it gpop(void) { struct it t = st[--sp]; return t; }
static int at(const struct nums *v, int i) { return v->v[i]; }
static int last(struct nums *v) { int x = v->v[v->n - 1]; v->v[0] = x; return x; }
int main(void) {
  struct vec l = {calloc(3, sizeof(struct it)), 0, 3}; if (!l.items) return 1; st = calloc(2, sizeof *st); if (!st) { free(l.items); return 1; }
  for (int i = 0; i < 3; i++) { l.items[l.n].k = i; l.items[l.n++].str = strndup("abcd", i + 1); }
  st[sp++].str = strdup("g");
  struct it a = pop(&l), b = pop2(&l), c = gpop(); printf("%s %s %s %d\n", a.str, b.str, c.str, l.n); free(a.str); free(b.str); free(c.str);
  free(l.items[0].str); free(l.items); free(st);
  struct nums m = {calloc(2, sizeof(int)), 2}; if (!m.v) return 1; m.v[1] = 4; printf("%d %d\n", at(&m, 0), last(&m)); free(m.v);
  return 0;
}
