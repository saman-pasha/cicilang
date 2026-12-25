/* a record that owns, moved whole through a local pointer to an element */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct it { int k; own char *str; };
struct vec { own struct it *items; int n, cap; };
struct wrap { struct vec v; int m; };
static void swap2(struct vec *l) { struct it *x = &l->items[1]; struct it *y = &l->items[2]; struct it t = move(*x); *x = move(*y); *y = move(t); }
static void swap3(struct vec *l) { struct it *x = &l->items[0]; struct it t = {0}; t = move(*x); *x = move(l->items[2]); l->items[2] = move(t); }
static void again(struct vec *l) { for (struct it *p = l->items; p < l->items + l->n; p++) { struct it t = move(*p); free(t.str); t.str = strdup("n"); t.k++; *p = move(t); } }
static void inside(struct vec *l) { struct wrap w = {move(*l), 1}; w.v.n = 2; free(w.v.items[2].str); *l = move(w.v); }
static struct it out(struct vec *l, int i) { struct it *x = &l->items[i]; struct it t = move(*x); return t; }
static void show(const struct vec *l) { for (int i = 0; i < l->n; i++) printf("%d%s ", l->items[i].k, l->items[i].str); puts(""); }
int main(void) {
  struct vec l = {calloc(3, sizeof(struct it)), 3, 3}; if (!l.items) return 1;
  for (int i = 0; i < 3; i++) { l.items[i].k = i; l.items[i].str = strndup("abc", i + 1); }
  show(&l); swap2(&l); show(&l); swap3(&l); show(&l);
  struct it o = out(&l, 1); puts(o.str); l.items[1] = move(o); again(&l); inside(&l); show(&l);
  for (int i = 0; i < l.n; i++) free(l.items[i].str); free(l.items); return 0;
}
