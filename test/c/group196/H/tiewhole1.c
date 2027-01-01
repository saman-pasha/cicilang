/* a member tied to an own field of its struct, across functions, a realloc that fails and a move */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct b { own char *d; char *e tie d; int n; };
static void drop(struct b *b) { free(b->d); b->d = NULL; }
static void init(struct b *b, const char *s) { b->d = strdup(s); b->e = b->d; b->n = 0; }
static void grow(struct b *b) { size_t k = b->e - b->d; own char *t = realloc(b->d, 40); if (!t) return; b->d = move(t); b->e = b->d + k; }
static void step(struct b *b) { if (b->e && *b->e) b->e++; }
static int at(const struct b *b) { return b->e ? *b->e : -1; }
static own struct b *mk(const char *s) { own struct b *b = calloc(1, sizeof *b); if (!b) return NULL; b->d = strdup(s); b->e = b->d; return b; }
int main(void) { struct b b; init(&b, "abc"); step(&b); grow(&b); step(&b); printf("%c\n", at(&b)); if (b.e) puts(b.e); struct b c = move(b); if (c.e) puts(c.e); step(&c); drop(&c); init(&c, "xy"); puts(c.e ? c.e : "-"); drop(&c); own struct b *h = mk("heap"); if (h) { step(h); puts(h->e ? h->e : "-"); free(h->d); free(h); } return 0; }
