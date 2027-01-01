#include <stdio.h>
#include <stdlib.h>
struct node { int v; own struct node *next; };
struct list { own struct node *head; int n; };
static own struct node *cons(int v, own struct node *next) { own struct node *n = malloc(sizeof *n); n->v = v; n->next = move(next); return n; }
static void nfree(own struct node *n) { while (n) { own struct node *t = move(n->next); free(n); n = move(t); } }
static int popall(own struct node *q) { int s = 0; while (q) { own struct node *h = move(q); q = move(h->next); s = s * 10 + h->v; free(h); } return s; }
static int pop2(own struct node *q) { int r = 0; if (q) { own struct node *h = move(q); q = move(h->next); r += h->v; free(h); } if (q) { own struct node *h = q; q = move(h->next); r += h->v; free(h); } nfree(move(q)); return r; }
static int second(own struct node *q) { own struct node *n = move(q->next); q->next = move(n->next); int r = n->v; free(n); n = move(q->next); r += n->v; nfree(move(n)); free(q); return r; }
static int walk(own struct node *q) { own struct node *h = move(q->next); free(q); q = move(h); h = move(q->next); int r = q->v; free(q); nfree(move(h)); return r; }
static int take(struct list *l) { if (!l->head) return -1; own struct node *h = move(l->head); l->head = move(h->next); l->n--; int v = h->v; free(h); return v; }
static own struct node *rev(own struct node *q) { own struct node *r = NULL; while (q) { own struct node *h = move(q); q = move(h->next); h->next = move(r); r = move(h); } return r; }
static own struct node *mk(int k) { own struct node *q = NULL; for (; k; k--) q = cons(k, move(q)); return q; }
int main(void) {
  printf("%d %d %d %d %d\n", popall(mk(4)), pop2(mk(3)), second(mk(4)), walk(mk(3)), popall(rev(mk(5))));
  struct list l = {mk(3), 3}; int a = take(&l), b = take(&l); printf("%d %d %d %d %d\n", a, b, l.n, take(&l), take(&l)); nfree(move(l.head)); return 0; }
