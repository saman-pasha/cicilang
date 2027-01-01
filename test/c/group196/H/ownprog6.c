/* a sorted singly linked list: insert, remove, reverse */
#include <stdio.h>
#include <stdlib.h>
struct n { int v; own struct n *next; };
struct list { own struct n *head; int len; };
static int push(struct list *l, int v) { own struct n *x = malloc(sizeof *x); if (!x) return -1; x->v = v; x->next = l->head; l->head = x; l->len++; return 0; }
static int pop(struct list *l, int *out) { if (!l->head) return 0; own struct n *x = l->head; *out = x->v; l->head = x->next; free(x); l->len--; return 1; }
static void reverse(struct list *l) { own struct n *r = NULL; while (l->head) { own struct n *x = l->head; l->head = x->next; x->next = r; r = x; } l->head = r; }
static int sum(const struct list *l) { int s = 0; for (const struct n *p = l->head; p; p = p->next) s += p->v; return s; }
static void clear(struct list *l) { int v; while (pop(l, &v)) { } }
int main(void) { struct list l = {0}; for (int i = 1; i < 6; i++) if (push(&l, i) < 0) { clear(&l); return 1; } int v; if (pop(&l, &v)) printf("%d\n", v); reverse(&l); for (const struct n *p = l.head; p; p = p->next) printf("%d ", p->v); printf("%d %d\n", sum(&l), l.len); clear(&l); return 0; }
