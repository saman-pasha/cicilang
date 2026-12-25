/* a buffer that grows from null: the owner is null still where realloc fails, and the new block's fields hold no value under the new name either */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct str { own char *s; };
struct list { own struct str *v; int n; };
static own struct str *split(const char *s, char sep, int *n) {
  own struct str *v = NULL; *n = 0;
  for (;;) {
    const char *e = strchr(s, sep); size_t k = e ? (size_t)(e - s) : strlen(s);
    own struct str *t = realloc(v, (*n + 1) * sizeof *t);
    if (!t) return v;
    v = move(t); v[(*n)++].s = strndup(s, k);
    if (!e) return v;
    s = e + 1;
  }
}
static own int *squares(int k) { own int *v = NULL; for (int i = 1; i <= k; i++) { own int *t = realloc(v, i * sizeof *t); if (!t) return v; v = move(t); v[i - 1] = i * i; } return v; }
static own int *two(void) { own int *v = NULL; own int *t = realloc(v, 8); if (!t) return NULL; free(v); v = move(t); own int *u = realloc(v, 16); if (!u) { free(v); return NULL; } u[3] = 5; return u; }
static void given(own struct str *p) { own struct str *t = malloc(sizeof *t); if (!t) { free(p->s); free(p); return; } free(p->s); free(p); p = move(t); p->s = strdup("g"); puts(p->s); free(p->s); free(p); }
int main(void) {
  int n; own struct str *v = split("one,two,,three", ',', &n); if (!v) return 1;
  for (int i = 0; i < n; i++) { printf("[%s]", v[i].s); free(v[i].s); } puts(""); free(v);
  own int *q = squares(4); if (q) printf("%d %d\n", q[0], q[3]); free(q); own int *u = two(); if (u) printf("%d\n", u[3]); free(u);
  own struct str *a = NULL; own struct str *t = malloc(sizeof *t); if (!t) return 1; a = move(t); a->s = strdup("a"); own struct str *w = move(a); puts(w->s); free(w->s); free(w);
  own struct str *c = NULL; own struct str *d = realloc(c, sizeof *d); if (!d) return 1; c = move(d); c->s = strdup("c"); puts(c->s); free(c->s); free(c);
  struct list l = {0}; for (int i = 0; i < 3; i++) { own struct str *x = realloc(l.v, (l.n + 1) * sizeof *x); if (!x) break; l.v = move(x); l.v[l.n++].s = strndup("abc", i + 1); }
  for (int i = 0; i < l.n; i++) { printf("%s ", l.v[i].s); free(l.v[i].s); } puts(""); free(l.v);
  own struct str *z = calloc(1, sizeof *z); if (z) given(move(z));
  return 0;
}
