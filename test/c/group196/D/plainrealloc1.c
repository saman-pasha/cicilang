// realloc over an owner, its result in a plain pointer: the old block is the owner's where the result is null (1.6.214)
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct buf { own char *data; size_t len, cap; } buf;
struct item { own char *s; int n; };
struct vec { own struct item *v; int n; };
static int put(buf *b, const char *s) {
  size_t n = strlen(s);
  if (b->len + n + 1 > b->cap) { char *q = realloc(b->data, b->len + n + 9); if (!q) return -1; b->data = q; b->cap = b->len + n + 9; }
  memcpy(b->data + b->len, s, n + 1); b->len += n; return 0;
}
static void grow(buf *b, size_t n) { char *q; q = realloc(b->data, n); if (q) { b->data = q; b->cap = n; } }
static void until(buf *b, size_t n) { while (b->cap < n) { char *q = realloc(b->data, b->cap * 2 + 1); if (q == NULL) break; b->data = q; b->cap = b->cap * 2 + 1; } }
static int add(struct vec *v, const char *s) { struct item *q = realloc(v->v, (v->n + 1) * sizeof *q); if (!q) return 0; v->v = q; v->v[v->n].s = strdup(s); v->v[v->n].n = v->n; return ++v->n; }
static own char *twice(const char *s) {
  own char *d = strdup(s); if (!d) return NULL;
  size_t n = strlen(s); char *q = realloc(d, 2 * n + 1); if (!q) { free(d); return NULL; }
  d = q; memcpy(d + n, d, n); d[2 * n] = 0; return d;
}
int main(void) {
  buf b = {0}; put(&b, "abc"); put(&b, "defghijklmnop"); grow(&b, 64); until(&b, 200);
  printf("%s %zu %d\n", b.data, b.len, b.cap >= 200); free(b.data);
  struct vec v = {0}; add(&v, "x"); add(&v, "yz");
  for (int i = 0; i < v.n; i++) { printf("%s%d ", v.v[i].s, v.v[i].n); free(v.v[i].s); }
  free(v.v);
  own char *t = twice("ab"); if (t) puts(t); free(t);
  return 0;
}
