/* the elements of heap memory that hold a borrow each: a constant index has a key of its own, a computed one the block's */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct sub { const char *ud; int n; };
struct vec { const char *v[4]; int n; };
static void say(const struct sub *s) { puts(s->ud); }
static void each(const char **v, int n) { for (int i = 0; i < n; i++) if (v[i]) puts(v[i]); }
static void all(const struct sub *s, int n) { for (int i = 0; i < n; i++) puts(s[i].ud); }
static int cmp(const void *a, const void *b) { return strcmp(((const struct sub *)a)->ud, ((const struct sub *)b)->ud); }
static int cmpn(const void *a, const void *b) { return ((const struct sub *)a)->n - ((const struct sub *)b)->n; }
static const char **at(const char **v, int i) { return &v[i]; }
static void chars(const char *t) { for (; *t; t++) putchar(*t); puts(""); }
static void set(struct sub *s, const char *u) { s->ud = u; }
static int len(const char *const *v) { int n = 0; while (v[n]) n++; return n; }
static void setlit(void) { own struct sub *s = calloc(1, sizeof *s); if (!s) return; { char w[4] = "ghi"; set(s, w); } s->ud = "lit"; const char *t = s->ud; puts(t); free(s); }
int main(int c, char **a) {
  const char **v = calloc(3, sizeof *v); if (!v) return 1;
  for (int i = 0; i < 2; i++) { char w[8]; snprintf(w, sizeof w, "w%d", i); v[0] = w; v[1] = "x"; each(v, 3); }
  { char b[4] = "bbb"; v[0] = b; each(v, 3); } v[0] = "c"; puts(v[0]); each(v, 3);
  { char w[4] = "abc"; *v = w; puts(*v); } *v = "l"; puts(*v);
  { char w[4] = "def"; const char **p = v; *p++ = w; *p++ = w; each(v, 3); printf("%d\n", (int)(p - v)); }
  for (int i = 0; i < 2; i++) { char w[8]; snprintf(w, sizeof w, "y%d", i); v[i] = w; puts(v[i]); }
  free(v);
  const char **g = calloc(2, sizeof *g); if (!g) return 1;
  { char w[4] = "stu"; g[0] = w; } g[1] = "vwx"; chars(g[1]); printf("%d\n", (int)(at(g, 1) - g)); free(g);
  own struct sub *s = calloc(3, sizeof *s); if (!s) return 1;
  { char w[4] = "ghi"; s[1].ud = w; s[0].ud = "z"; s[0].n = 3; all(s, 2); qsort(s, 2, sizeof *s, cmp); }
  s[0].ud = "y"; s[1].n = 5; qsort(s, 2, sizeof *s, cmpn); printf("%d %d\n", s[0].n, s[1].n);
  { char w[4] = "jkl"; s[1].ud = w; } s[0].ud = "q"; puts(s->ud); say(&s[0]); puts(s[0].ud);
  s[1].ud = "r"; all(s, 2);
  { char w[4] = "abc"; s[0].ud = w; } struct sub *q = &s[1]; q->ud = "x"; puts(q->ud); q = &s[2]; q->ud = "v"; puts(q->ud); s[0].ud = "y"; all(s, 2);
  { char w[4] = "def"; const char **r = &s->ud; *r = w; } const char **r = &s->ud; *r = "u"; s->ud = "t"; puts(s->ud);
  { char w[4] = "ghi"; set(s, w); say(s); } s->ud = "p"; puts(s->ud); free(s);
  own struct vec *t = calloc(1, sizeof *t); if (!t) return 1;
  { char w[4] = "mno"; t->v[1] = w; puts(t->v[1]); } t->v[0] = "k"; puts(t->v[0]); t->v[1] = NULL; printf("%d\n", t->n); free(t);
  const char **e = calloc(c + 1, sizeof *e); if (!e) return 1;
  for (int i = 0; i < c; i++) e[i] = a[i];
  printf("%d\n", len(e)); free(e);
  int **m = malloc(2 * sizeof *m); if (!m) return 1;
  int x[2] = {1, 2}, y[2] = {3, 4}; m[0] = x; m[1] = y; printf("%d %d\n", m[0][1], m[1][0]); free(m);
  setlit();
  return 0;
}
