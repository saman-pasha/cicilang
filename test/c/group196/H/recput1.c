/* a record that owns, moved whole out of a parameter's object into an element, a field or another object */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct it { int k; own char *str; };
struct vec { own struct it *items; int n, cap; };
struct tab { struct it v[3]; int n; };
static int push(struct vec *l, struct it *v) {
  if (l->n == l->cap) { int c = l->cap ? 2 * l->cap : 2; own struct it *t = realloc(l->items, c * sizeof *t); if (!t) return -1; l->items = move(t); l->cap = c; }
  l->items[l->n++] = move(*v); *v = (struct it){0};
  return 0;
}
static void put(struct tab *t, struct it *v) { t->v[t->n++] = move(*v); v->str = NULL; }
static void first(struct vec *l, struct it *v) { free(l->items[0].str); l->items[0] = move(*v); v->str = NULL; v->k = 0; }
static void init(struct it *l, struct it *v) { *l = move(*v); *v = (struct it){0}; }
int main(void) {
  struct vec l = {0}; const char *w[] = {"a", "b", "c", "d", "e"};
  for (int i = 0; i < 5; i++) { struct it x = {i, strdup(w[i])}; if (push(&l, &x)) free(x.str); else if (x.str) puts("kept"); }
  struct it y = {9, strdup("nine")}; first(&l, &y); free(y.str);
  for (int i = 0; i < l.n; i++) printf("%d%s ", l.items[i].k, l.items[i].str); puts("");
  struct tab t = {0}; struct it z = {7, strdup("z")}; put(&t, &z); z.str = strdup("zz"); put(&t, &z); printf("%s %s %d\n", t.v[0].str, t.v[1].str, z.str == NULL);
  for (int i = 0; i < t.n; i++) free(t.v[i].str);
  struct it q, r = {3, strdup("r")}; init(&q, &r); puts(q.str); free(q.str); free(r.str);
  for (int i = 0; i < l.n; i++) free(l.items[i].str); free(l.items);
  return 0;
}
