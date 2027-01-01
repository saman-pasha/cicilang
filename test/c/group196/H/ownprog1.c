/* an open-addressing table of string keys */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct ent { own char *key; int val; };
struct map { own struct ent *tab; size_t cap, n; };
static size_t hash(const char *s) { size_t h = 5381; while (*s) h = h * 33 + (unsigned char)*s++; return h; }
static int map_init(struct map *m, size_t cap) { m->tab = calloc(cap, sizeof *m->tab); m->cap = m->tab ? cap : 0; m->n = 0; return m->tab != NULL; }
static struct ent *find(struct ent *tab, size_t cap, const char *key) tie tab;
static struct ent *find(struct ent *tab, size_t cap, const char *key) tie tab { size_t i = hash(key) & (cap - 1); while (tab[i].key && strcmp(tab[i].key, key) != 0) i = (i + 1) & (cap - 1); return &tab[i]; }
static int grow(struct map *m) {
  size_t cap = m->cap * 2; own struct ent *nt = calloc(cap, sizeof *nt); if (!nt) return 0;
  for (size_t i = 0; i < m->cap; i++) if (m->tab[i].key) { struct ent *e = find(nt, cap, m->tab[i].key); e->key = move(m->tab[i].key); e->val = m->tab[i].val; }
  free(m->tab); m->tab = nt; m->cap = cap; return 1;
}
static int put(struct map *m, const char *key, int val) {
  if (m->n * 2 >= m->cap && !grow(m)) return 0;
  struct ent *e = find(m->tab, m->cap, key);
  if (!e->key) { e->key = strdup(key); if (!e->key) return 0; m->n++; }
  e->val = val; return 1;
}
static int get(const struct map *m, const char *key, int *out) { for (size_t i = 0; i < m->cap; i++) if (m->tab[i].key && strcmp(m->tab[i].key, key) == 0) { *out = m->tab[i].val; return 1; } return 0; }
static void map_free(struct map *m) { for (size_t i = 0; i < m->cap; i++) free(m->tab[i].key); free(m->tab); m->tab = NULL; m->cap = m->n = 0; }
int main(void) { struct map m; if (!map_init(&m, 4)) return 1; const char *w[] = { "one", "two", "three", "four", "five", "two" }; for (int i = 0; i < 6; i++) if (!put(&m, w[i], i)) { map_free(&m); return 1; } int v = 0; for (int i = 0; i < 5; i++) if (get(&m, w[i], &v)) printf("%s %d\n", w[i], v); printf("%zu\n", m.n); map_free(&m); return 0; }
