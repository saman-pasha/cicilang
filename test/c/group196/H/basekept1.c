/* an own list cut, joined and sorted through the plain pointer that reaches the field: the pointer stays, whatever the field gives away */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct node { int k; own struct node *next; };
struct s { own char *a; int n; };
static void drop(own struct node *l) { while (l) { own struct node *n = move(l->next); free(l); l = move(n); } }
static own struct node *cons(int k, own struct node *l) { own struct node *t = calloc(1, sizeof *t); if (!t) { drop(move(l)); return NULL; } t->k = k; t->next = move(l); return move(t); }
static void show(const struct node *l) { for (; l; l = l->next) printf("%d ", l->k); puts(""); }
static own struct node *merge(own struct node *a, own struct node *b) { if (!a) return move(b); if (!b) return move(a); if (a->k <= b->k) { a->next = merge(move(a->next), move(b)); return move(a); } b->next = merge(move(a), move(b->next)); return move(b); }
static own struct node *sort(own struct node *l) {
  if (!l || !l->next) return move(l);
  struct node *slow = l, *fast = l->next; while (fast && fast->next) { slow = slow->next; fast = fast->next->next; }
  own struct node *r = move(slow->next); slow->next = NULL;
  own struct node *a = sort(move(l)); own struct node *b = sort(move(r)); return merge(move(a), move(b));
}
static void cut(struct node *l, int n) { struct node *p = l; while (n-- > 1 && p->next) p = p->next; own struct node *r = move(p->next); p->next = NULL; struct node *z = r; if (z) printf("cut %d\n", z->k); drop(move(r)); }
static void after(struct node *l, int k, int v) { struct node *p; for (p = l; p->next; p = p->next) if (p->k == k) break; own struct node *t = cons(v, move(p->next)); p->next = move(t); }
static void del(struct node *l, int k) { struct node *q = l, *p = l->next; while (p && p->k != k) { q = p; p = p->next; } if (p) { own struct node *r = move(q->next); q->next = move(r->next); free(r); } }
static void one(struct node *l) { struct node *p = l; if (p->next) { struct node *q = p; own struct node *r = move(q->next); struct node *z = r; printf("%d\n", z->k); q->next = move(r->next); free(r); } }
static void odd(struct node *l) { struct node *p = l; while (p) { struct node *nx = p->next; if (nx && nx->k % 2) { own struct node *r = move(p->next); p->next = move(r->next); free(r); } p = p->next; } }
static void set(struct s *x, int c) { struct s *p = x; if (c) { struct s *q = p; free(q->a); q->a = NULL; } p = x; free(p->a); p->a = strdup("z"); }
static own char *out(int c) { struct s v = {strdup("o"), 1}; struct s *p = &v; if (c) { struct s *q = p; return move(q->a); } free(v.a); return NULL; }
static void eat(own char *t) { puts(t ? t : "-"); free(t); }
int main(int c, char **v) {
  own struct node *l = NULL; int x = 7; for (int i = 0; i < 12; i++) { x = x * 13 % 101; l = cons(x, move(l)); }
  l = sort(move(l)); show(l); if (!l) return 1; after(l, 20, 21); after(l, 1000, 99); show(l); del(l, 21); show(l); odd(l); show(l); one(l); show(l); cut(l, 2); show(l); drop(move(l));
  struct s a = {strdup("k"), 1}, b = {strdup("m"), 1}; set(&a, c); struct s *q = &a; puts(q->a); eat(q->a); q = &b; eat(move(q->a)); eat(out(c)); eat(out(0));
  return 0;
}
