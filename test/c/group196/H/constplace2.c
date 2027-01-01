/* a pointer to a member of what a parameter points to, the parameter moved on after it: not the member of the next one */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct buf { own char *data; int n; };
struct node { struct buf v; struct node *next; };
static void set(struct buf *b, const char *s) { free(b->data); b->data = strdup(s); b->n++; }
static void walk(struct node *p) { struct buf *b = &p->v; set(b, "one"); p = p->next; set(&p->v, "two"); puts(b->data); puts(p->v.data); char *q = b->data; set(&p->v, "three"); puts(q); }
int main(void) { struct node b = {0}, a = {0}; a.next = &b; walk(&a); free(a.v.data); free(b.v.data); return 0; }
