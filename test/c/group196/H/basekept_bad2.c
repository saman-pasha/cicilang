/* a pointer that walked past the field */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct job { int pri; own char *name; };
struct st { struct job v[4]; int n; };
struct node { int k; own struct node *next; };
static void f(struct node *l) { struct node *p = l, *q = l; while (p->next) p = p->next; if (q->next) { own struct node *r = move(q->next); q->next = NULL; if (r) { free(r->next); free(r); } } printf("%d\n", p->k); }
int main(void) { own struct node *l = calloc(1, sizeof *l); if (!l) return 1; l->next = calloc(1, sizeof *l); f(l); free(l); return 0; }
