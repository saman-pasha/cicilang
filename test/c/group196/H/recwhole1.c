/* a record that owns, moved whole: a swap of two elements in each place that C keeps them in */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct job { int pri; own char *name; };
struct st { struct job v[8]; int n; };
struct heap { own struct job *a; int n, cap; };
struct two { struct job a, b; };
struct in { struct job j[2]; };
struct big { struct in g[2]; int n; };
static struct job g; static struct job tab[3];
struct pair { own char *a, *b; }; static struct pair half(const char *s) { struct pair p = {strdup(s), NULL}; return move(p); }
static struct job mk(int p, const char *s) { struct job j = {p, strdup(s)}; return move(j); }
static void swp(struct job *a, int i, int j) { struct job t = move(a[i]); a[i] = move(a[j]); a[j] = move(t); }
static void swp2(struct job *a, int i, int j) { struct job t = {0}; t = move(a[i]); a[i] = move(a[j]); a[j] = move(t); }
static void swp3(struct job *a, struct job *b) { struct job t = move(*a); *a = move(*b); *b = move(t); }
static void swp4(struct st *s, int i, int j) { struct job t = move(s->v[i]); s->v[i] = move(s->v[j]); s->v[j] = move(t); }
static void swp5(struct two *s) { struct job t = move(s->a); s->a = move(s->b); s->b = move(t); }
static void rot(struct job *a, int n) { struct job t = move(a[0]); for (int i = 0; i + 1 < n; i++) a[i] = move(a[i + 1]); a[n - 1] = move(t); }
static void rot2(struct job *a, struct job *e) { struct job t = move(*a); struct job *p = a; for (; p + 1 < e; p++) p[0] = move(p[1]); *p = move(t); }
static void bubble(struct job *a, int n) { for (int i = 1; i < n; i++) for (int j = i; j > 0 && a[j].pri < a[j - 1].pri; j--) { struct job t = move(a[j]); a[j] = move(a[j - 1]); a[j - 1] = move(t); } }
static void insert(struct job *a, int n) { for (int i = 1; i < n; i++) { struct job t = move(a[i]); int j = i; while (j > 0 && a[j - 1].pri < t.pri) { a[j] = move(a[j - 1]); j--; } a[j] = move(t); } }
static void show(const struct job *a, int n) { for (int i = 0; i < n; i++) printf("%d%s ", a[i].pri, a[i].name ? a[i].name : "-"); puts(""); }
static void clear(struct job *a, int n) { for (int i = 0; i < n; i++) { free(a[i].name); a[i].name = NULL; } }
/* a binary heap in an own buffer */
static int push(struct heap *h, int pri, const char *name) {
  if (h->n == h->cap) { int cap = h->cap ? h->cap * 2 : 4; own struct job *a = realloc(h->a, cap * sizeof *a); if (!a) return -1; h->a = move(a); h->cap = cap; }
  int i = h->n++; h->a[i].pri = pri; h->a[i].name = strdup(name);
  while (i > 0) { int p = (i - 1) / 2; if (h->a[p].pri >= h->a[i].pri) break; struct job t = move(h->a[p]); h->a[p] = move(h->a[i]); h->a[i] = move(t); i = p; }
  return 0;
}
static struct job pop(struct heap *h) {
  struct job out = move(h->a[0]); h->n--;
  if (h->n) {
    h->a[0] = move(h->a[h->n]); int i = 0;
    for (;;) { int l = 2 * i + 1, r = l + 1, m = i; if (l < h->n && h->a[l].pri > h->a[m].pri) m = l; if (r < h->n && h->a[r].pri > h->a[m].pri) m = r; if (m == i) break; struct job t = move(h->a[m]); h->a[m] = move(h->a[i]); h->a[i] = move(t); i = m; }
  }
  return move(out);
}
static void spush(struct st *s, struct job j) { s->v[s->n++] = move(j); }
static struct job spop(struct st *s) { return move(s->v[--s->n]); }
static void put(struct st *s, const char *b) { s->v[s->n].pri = s->n; s->v[s->n++].name = strdup(b); }
static own char *take(struct st *s) { return move(s->v[--s->n].name); }
static void last(struct st *s) { s->n--; puts(s->v[s->n].name); free(s->v[s->n].name); }
static void bset(struct big *b, int i, int k, const char *s) { free(b->g[i].j[k].name); b->g[i].j[k].name = strdup(s); }
static struct job btake(struct big *b, int i, int k) { return move(b->g[i].j[k]); }
static struct job grab(struct job *s) { struct job r = move(*s); s->name = NULL; s->pri = 0; return move(r); }
int main(void) {
  struct job a[4] = {{0}}; const char *n[] = {"d", "b", "a", "c"}; int p[] = {4, 2, 1, 3};
  for (int i = 0; i < 4; i++) { a[i].pri = p[i]; a[i].name = strdup(n[i]); }
  swp(a, 0, 3); show(a, 4); swp2(a, 1, 2); show(a, 4); swp3(&a[0], &a[1]); show(a, 4);
  { struct job t = move(a[0]); a[0] = move(a[1]); a[1] = move(t); show(a, 4); }
  for (int i = 0; i < 3; i += 2) { struct job t = move(a[i]); a[i] = move(a[i + 1]); a[i + 1] = move(t); } show(a, 4);
  rot(a, 4); show(a, 4); rot2(a, a + 4); show(a, 4); bubble(a, 4); show(a, 4); insert(a, 4); show(a, 4); clear(a, 4);
  own struct job *b = calloc(3, sizeof *b); if (!b) return 1;
  b[0] = mk(1, "x"); b[1].name = strdup("y"); for (int i = 0; i < 2; i++) { struct job t = move(b[i]); b[i] = move(b[i + 1]); b[i + 1] = move(t); } show(b, 3); clear(b, 3); free(b);
  struct st s = {0}; put(&s, "p"); put(&s, "q"); put(&s, "r"); swp4(&s, 0, 2); show(s.v, 3); { own char *t = take(&s); puts(t); free(t); } last(&s); last(&s);
  for (int i = 0; i < 3; i++) spush(&s, mk(i, n[i])); while (s.n) { struct job j = spop(&s); printf("%s ", j.name); free(j.name); } puts("");
  struct two w = {{1, strdup("one")}, {2, strdup("two")}}; swp5(&w); swp3(&w.a, &w.b); swp5(&w); puts(w.a.name); free(w.a.name); free(w.b.name);
  struct heap h = {0}; for (int i = 0; i < 4; i++) push(&h, p[i], n[i]); push(&h, 9, "z"); while (h.n) { struct job j = pop(&h); printf("%d%s ", j.pri, j.name); free(j.name); } puts(""); free(h.a);
  own struct big *k = calloc(1, sizeof *k); if (!k) return 1;
  bset(k, 1, 1, "a"); bset(k, 1, 1, "b"); bset(k, 0, 1, "c"); struct job j = btake(k, 1, 1); puts(j.name); free(j.name); j = btake(k, 0, 1); puts(j.name); free(j.name); free(k);
  struct job x = mk(7, "seven"), y = grab(&x); printf("%d %s %d\n", y.pri, y.name, x.name == NULL); free(y.name); free(x.name);
  g = mk(1, "g"); puts(g.name); tab[1] = move(g); { struct job t = move(tab[1]); tab[1] = move(tab[2]); tab[2] = move(t); } printf("%s %d\n", tab[2].name, tab[1].name == NULL); { struct job t = move(tab[2]); free(t.name); }
  { struct job r[2] = {{0}}; r[0] = mk(1, "al"); struct job *z = &r[0]; struct job t = move(*z); *z = move(r[1]); r[1] = move(t); puts(r[1].name); }
  { struct job q[2] = {{0}}; struct job t = mk(1, "cp"); q[0] = t; puts(q[0].name); free(t.name); }
  own struct pair *u = calloc(2, sizeof *u); if (!u) return 1; u[1] = half("h"); puts(u[1].a); free(u[1].a); free(u);
  own struct job *e = calloc(2, sizeof *e); if (!e) return 1; e[0] = move(e[1]); printf("%d\n", e[0].name == NULL); free(e);
  return 0;
}
