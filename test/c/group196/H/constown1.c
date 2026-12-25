/* what a pointer to a const object may do with the elements that the object owns */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct it { int k; own char *str; char *note; };
struct vec { own struct it *items; int n, cap; };
struct view { struct it *at; const struct vec *of; };
static void bump(struct it *p) { p->k++; }
static int width(struct it *p) { return (int)strlen(p->str); }
static void reset(struct it *p) { free(p->str); p->str = strdup("reset"); }
static void f(const struct vec *l) { bump(&l->items[1]); printf("%d\n", width(&l->items[1])); struct it *p = &l->items[0]; bump(p); p->k = 7; l->items[1].k += 2; l->items[1].note = "n"; }
static void g(const struct view *v) { free(v->at->str); v->at->str = strdup("new"); reset(v->at); }
int main(void) {
  struct vec l = {calloc(2, sizeof(struct it)), 2, 2}; if (!l.items) return 1; l.items[0].str = strdup("a"); l.items[1].str = strdup("b");
  char *b = l.items[1].str; f(&l); puts(b);
  struct view w = {&l.items[0], &l}; g(&w);
  for (int i = 0; i < l.n; i++) { printf("%d%s ", l.items[i].k, l.items[i].str); free(l.items[i].str); } puts(""); free(l.items); return 0;
}
