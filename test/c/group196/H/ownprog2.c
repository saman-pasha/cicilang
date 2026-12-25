/* a growing vector of lines read and sorted */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct line { own char *text; size_t len; };
struct buf { own struct line *v; size_t n, cap; };
static int add(struct buf *b, const char *s) {
  if (b->n == b->cap) { size_t cap = b->cap ? b->cap * 2 : 4; own struct line *v = realloc(b->v, cap * sizeof *v); if (!v) return -1; b->v = v; b->cap = cap; }
  b->v[b->n].text = strdup(s); if (!b->v[b->n].text) return -1;
  b->v[b->n].len = strlen(s); b->n++; return 0;
}
static int cmp(const void *a, const void *b) { const struct line *x = a, *y = b; return strcmp(x->text, y->text); }
static void remove_at(struct buf *b, size_t i) { free(b->v[i].text); for (; i + 1 < b->n; i++) b->v[i] = move(b->v[i + 1]); b->n--; }
static void release(struct buf *b) { while (b->n > 0) free(b->v[--b->n].text); free(b->v); b->v = NULL; b->cap = 0; }
int main(void) { struct buf b = {0}; const char *in[] = { "pear", "apple", "fig", "kiwi", "date" }; for (size_t i = 0; i < 5; i++) if (add(&b, in[i]) < 0) { release(&b); return 1; } qsort(b.v, b.n, sizeof *b.v, cmp); remove_at(&b, 1); for (size_t i = 0; i < b.n; i++) printf("%s %zu\n", b.v[i].text, b.v[i].len); release(&b); return 0; }
