/* a second pointer into what the field held */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct job { int pri; own char *name; };
struct st { struct job v[4]; int n; };
struct node { int k; own struct node *next; };
static void f(struct node *l) { struct node *p = l; struct node *q = p->next; own struct node *r = move(p->next); if (r) free(r->next); free(r); p->next = NULL; if (q) printf("%d\n", q->k); }
int main(void) { own struct node *l = calloc(1, sizeof *l); if (!l) return 1; l->next = calloc(1, sizeof *l); f(l); free(l); return 0; }
