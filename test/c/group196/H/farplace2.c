/* what the texts keep: another object's grow, a pointer that moves on, a handed holder, a branch, a const callee, a copy */
#include <stdio.h>
#include <stdlib.h>
struct buf { own int *data; int n; };
struct ctx { struct buf *a, *b; struct ctx *next; };
static void growb(struct buf *b) { own int *d = (int *)malloc(4096); if (!d) exit(1); d[0] = 9; free(b->data); b->data = move(d); }
static int sum(const struct buf *b, const int *p) { return b->data[0] + *p; }
static void swapb(struct ctx *c) { struct buf *t = c->a; c->a = c->b; c->b = t; }
static int other(struct ctx *c) { int *q = &c->a->data[0]; growb(c->b); return *q; }
static int on(struct ctx *c) { int r = 0; int *q = 0; while (c) { q = &c->a->data[0]; r += *q; c = c->next; if (c) growb(c->a); r += *q; } return r; }
static int swapped(struct ctx *c) { int *q = &c->a->data[0]; swapb(c); growb(c->a); return *q; }
static int konst(struct ctx *c) { int *q = c->a->data; int s = sum(c->a, q); s += sum(c->a, &c->a->data[0]); return s + *q; }
static int branch(struct ctx *c, int k) { int x = 5; int *q = &x; if (k) q = &c->b->data[0]; int r = *q; growb(c->b); q = &x; return r + *q; }
static int again(struct buf **pp) { int *q = &(*pp)->data[0]; growb(*pp); q = &(*pp)->data[0]; return *q; }
int main(void) { struct buf a = { (int *)calloc(4, sizeof(int)), 1 }, b = { (int *)calloc(4, sizeof(int)), 1 }; if (!a.data || !b.data) exit(1); a.data[0] = 1; b.data[0] = 2; struct ctx d = { &b, &a, 0 }, c = { &a, &b, &d };
  printf("%d\n", other(&c)); printf("%d\n", on(&c)); printf("%d\n", swapped(&c)); printf("%d\n", konst(&c)); printf("%d\n", branch(&c, 1)); struct buf *p = &a; printf("%d\n", again(&p)); free(a.data); free(b.data); return 0; }
