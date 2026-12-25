/* an owner that holds a null takes no road where its test finds an object: a loop's first pass over an empty list */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct kv { own char *k, *v; own struct kv *next; }; struct sec { own char *name; own struct kv *kv; own struct sec *next; };
static own char *dup(const char *s, size_t n) { own char *p = malloc(n + 1); if (!p) abort(); memcpy(p, s, n); p[n] = 0; return move(p); }
static own struct sec *parse(const char *t) {
  own struct sec *l = NULL;
  while (*t) {
    const char *e = strchr(t, '\n'); size_t n = e ? (size_t)(e - t) : strlen(t);
    if (*t == '[') { own struct sec *s = calloc(1, sizeof *s); if (!s) abort(); s->name = dup(t + 1, n - 2); s->next = move(l); l = move(s); }
    else if (l && n) {
      const char *q = memchr(t, '=', n);
      if (q) { own struct kv *k = calloc(1, sizeof *k); if (!k) abort(); k->k = dup(t, q - t); k->v = dup(q + 1, t + n - q - 1); k->next = move(l->kv); l->kv = move(k); }
    }
    t += n + (e != NULL);
  }
  return move(l);
}
static void show(const struct sec *l) { for (; l; l = l->next) { printf("[%s]", l->name); for (const struct kv *e = l->kv; e; e = e->next) printf(" %s=%s", e->k, e->v); puts(""); } }
static void drop(own struct sec *l) { while (l) { while (l->kv) { own struct kv *n = move(l->kv->next); free(l->kv->k); free(l->kv->v); free(l->kv); l->kv = move(n); } own struct sec *n = move(l->next); free(l->name); free(l); l = move(n); } }
static int once(int c) { own struct kv *l = NULL; int n = 0; for (int i = 0; i < c; i++) { if (l == NULL) { l = calloc(1, sizeof *l); n++; } else { free(l->k); l->k = dup("again", 5); if (l != NULL) n += 10; } } if (l) { free(l->k); free(l); } return n; }
int main(void) { own struct sec *c = parse("orphan=1\n[net]\nhost=box\nport=80\n[log]\nlevel=3\n"); show(c); drop(move(c)); printf("%d\n", once(3)); return 0; }
