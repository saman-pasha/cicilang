#include <stdio.h>
#include <stdlib.h>
#include <string.h>
/* a block that realloc grew out of an own field behind a pointer holds what the old one's records did, which the field takes back with it */
struct cell { own char *t; int w; };
struct row { own struct cell *c; int n; };
struct table { own struct row *r; int n, cap; };
static struct cell cell(const char *s) { struct cell c = {strdup(s), (int)strlen(s)}; return move(c); }
static int addrow(struct table *t) {
  if (t->n == t->cap) { int c = t->cap ? 2 * t->cap : 2; own struct row *r = realloc(t->r, c * sizeof *r); if (!r) return -1; t->r = move(r); t->cap = c; }
  t->r[t->n].c = NULL; t->r[t->n].n = 0;
  return t->n++;
}
static int add(struct table *t, int i, const char *s) {
  struct row *r = &t->r[i];
  own struct cell *c = realloc(r->c, (r->n + 1) * sizeof *c);
  if (!c) return -1;
  r->c = move(c);
  r->c[r->n++] = cell(s);
  return 0;
}
static int add2(struct table *t, int i, const char *s) {
  own struct cell *c = (struct cell *)realloc(move(t->r[i].c), (t->r[i].n + 1) * sizeof *c);
  if (!c) return -1;
  t->r[i].c = move(c);
  t->r[i].c[t->r[i].n].t = strdup(s);
  t->r[i].c[t->r[i].n].w = (int)strlen(s);
  t->r[i].n++;
  return 0;
}
static int width(const struct table *t, int col) { int w = 0; for (int i = 0; i < t->n; i++) if (col < t->r[i].n && t->r[i].c[col].w > w) w = t->r[i].c[col].w; return w; }
static void show(const struct table *t) { for (int i = 0; i < t->n; i++) { for (int j = 0; j < t->r[i].n; j++) printf("%-*s|", width(t, j), t->r[i].c[j].t); puts(""); } }
static void done(struct table *t) { for (int i = 0; i < t->n; i++) { for (int j = 0; j < t->r[i].n; j++) free(t->r[i].c[j].t); free(t->r[i].c); } free(t->r); t->r = NULL; t->n = t->cap = 0; }
int main(void) {
  struct table t = {0};
  const char *d[][3] = {{"name", "qty", "at"}, {"apple", "3", "hall"}, {"fig", "12", "attic"}};
  for (int i = 0; i < 3; i++) {
    int r = addrow(&t);
    if (r < 0) { done(&t); return 1; }
    for (int j = 0; j < 3; j++) j % 2 ? add2(&t, r, d[i][j]) : add(&t, r, d[i][j]);
  }
  show(&t); done(&t);
  return 0;
}
