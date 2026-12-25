/* a node that a function is given and links: the field that it writes first is null, or has no value, at each call */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct node { int v; own char *s; own struct node *next; }; struct list { own struct node *head; int n; };
struct tree { int k; own struct tree *l, *r; };
static own struct node *insert(own struct node *l, own struct node *x);
static void drop(own struct node *l) { while (l) { own struct node *t = move(l->next); free(l->s); free(l); l = move(t); } }
static void push(struct list *l, own struct node *n) { n->next = move(l->head); l->head = move(n); l->n++; }
static own struct node *mk(int v) { own struct node *n = calloc(1, sizeof *n); if (n) n->v = v; return move(n); }
static own struct node *isort(own struct node *l) { own struct node *r = NULL; while (l) { own struct node *t = move(l->next); r = insert(move(r), move(l)); l = move(t); } return move(r); }
static own struct node *insert(own struct node *l, own struct node *x) { if (x) x->v += 10; if (!l || x->v <= l->v) { x->next = move(l); return move(x); } struct node *p = l; while (p->next && p->next->v < x->v) p = p->next; x->next = move(p->next); p->next = move(x); return move(l); }
static void both(own struct node *a, own struct node *b) { if (b) b->v++; b->next = move(a); printf("%d %d\n", b->v, b->next ? b->next->v : -1); drop(move(b)); }
static own struct node *reverse(own struct node *l) { own struct node *r = NULL; while (l) { own struct node *t = move(l->next); l->next = move(r); r = move(l); l = move(t); } return move(r); }
static own struct tree *join(own struct tree *root, own struct tree *l, own struct tree *r) { root->l = move(l); root->r = move(r); return move(root); }
static own struct tree *leaf(int k) { own struct tree *t = malloc(sizeof *t); if (!t) abort(); t->k = k; t->l = t->r = NULL; return move(t); }
static int sum(const struct tree *t) { return t ? t->k + sum(t->l) + sum(t->r) : 0; }
static void fell(own struct tree *t) { if (!t) return; fell(move(t->l)); fell(move(t->r)); free(t); }
int main(void) {
  struct list l = {0}; own struct node *n = malloc(sizeof *n); if (!n) return 1; n->v = 4; n->s = strdup("a"); push(&l, move(n));
  own struct node *m = mk(9); if (m) { m->s = strdup("b"); push(&l, move(m)); } push(&l, mk(3)); push(&l, calloc(1, sizeof(struct node)));
  l.head = isort(move(l.head)); for (struct node *p = l.head; p; p = p->next) printf("%d%s ", p->v, p->s ? p->s : "-"); puts("");
  l.head = reverse(move(l.head)); for (struct node *p = l.head; p; p = p->next) printf("%d ", p->v); printf("%d\n", l.n); drop(move(l.head));
  both(mk(5), mk(6));
  own struct tree *t = join(leaf(1), leaf(2), join(leaf(3), NULL, leaf(4))); printf("%d\n", sum(t)); fell(move(t)); return 0;
}
