// a function that returns a local pointer of static storage alone: a walk over a table, a list, a switch, a static local (1.6.214)
#include <stdio.h>
struct R { int k; const char *n; }; static struct R a[] = {{1, "a"}, {0, 0}}, b[] = {{5, "five"}, {6, "six"}, {0, 0}}; static struct R *last; struct N { int v; struct N *next; }; static struct N n2 = {2, 0}, n1 = {1, &n2}, *head = &n1;
static struct R *find(int k) { for (struct R *p = a; p->n; p++) if (p->k == k) return p; for (struct R *p = b; p->n; p++) if (p->k == k) { last = p; return p; } return NULL; }
static struct N *nth(int v) { struct N *q = head; while (q && q->v != v) q = q->next; return q; } static const char *name(int k) { const struct R *r = find(k); return r ? r->n : "none"; }
static const char *kind(int k) { const char *s; switch (k) { case 0: s = "zero"; break; case 1: s = "one"; break; default: s = "many"; } return s; } static int *cell(int i) { static int grid[4]; int *p = grid; p += i; return p; }
int main(void) { struct R *r = find(6); struct R *z = find(9); struct N *n = nth(2); const char *s = kind(1); int *c = cell(2); *c = 4; int *d = cell(2); r->k = 60; printf("%s %d %d %s %s %s %d %d\n", r->n, z == NULL, n->v, name(5), name(77), s, *d, last->k); return 0; }
