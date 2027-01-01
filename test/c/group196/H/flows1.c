/* a store of what a parameter's object holds is a flow: copies, a swap, a cursor, a lexer, links */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
// a member copied from one parameter to another
struct S1 { const char *p; int n; };
static void cp1(struct S1 *d, const struct S1 *s) { d->p = s->p; d->n = s->n; }
static int main1(void) { char b[4] = "abc"; struct S1 a = {b, 3}, c; cp1(&c, &a); printf("%s %d\n", c.p, c.n); return 0; }
// *d = *s over two parameters
struct S2 { const char *p; int n; };
static void cp2(struct S2 *d, const struct S2 *s) { *d = *s; }
static int main2(void) { char b[4] = "abc"; struct S2 a = {b, 3}, c; cp2(&c, &a); printf("%s %d\n", c.p, c.n); return 0; }
// two pointers swapped through their addresses
static void sw3(const char **a, const char **b) { const char *t = *a; *a = *b; *b = t; }
static int main3(void) { char x[4] = "ab", y[4] = "cd"; const char *p = x, *q = y; sw3(&p, &q); printf("%s %s\n", p, q); return 0; }
// a cursor moved through its address
static int num4(const char **ps) { const char *s = *ps; int v = 0; while (*s >= '0' && *s <= '9') v = v * 10 + (*s++ - '0'); *ps = s; return v; }
static int main4(void) { char b[8] = "12+34"; const char *p = b; int x = num4(&p); p++; int y = num4(&p); printf("%d %d %d\n", x, y, *p == 0); return 0; }
// a lexer's token stored from its cursor
struct T5 { const char *s; int n; };
struct L5 { const char *cur; struct T5 tok; };
static void next5(struct L5 *l) { while (*l->cur == ' ') l->cur++; const char *b = l->cur; while (*l->cur && *l->cur != ' ') l->cur++; l->tok.s = b; l->tok.n = (int)(l->cur - b); }
static int main5(void) { char b[8] = " ab cd"; struct L5 l = {b, {0, 0}}; next5(&l); printf("%.*s\n", l.tok.n, l.tok.s); next5(&l); printf("%.*s\n", l.tok.n, l.tok.s); return 0; }
// a member of a parameter's object stored in another of its members
struct L6 { const char *cur, *tok; };
static void next6(struct L6 *l) { l->tok = l->cur; l->cur++; }
static int main6(void) { char b[4] = "abc"; struct L6 l = {b, 0}; next6(&l); next6(&l); printf("%s %s\n", l.tok, l.cur); return 0; }
// two nodes linked both ways, and one unlinked
struct N7 { struct N7 *next, *prev; int v; };
static void lnk7(struct N7 *a, struct N7 *b) { a->next = b; b->prev = a; }
static void unl7(struct N7 *n) { n->prev->next = n->next; n->next->prev = n->prev; }
static int main7(void) { struct N7 a = {0, 0, 1}, b = {0, 0, 2}, c = {0, 0, 3}; lnk7(&a, &b); lnk7(&b, &c); unl7(&b); printf("%d %d\n", a.next->v, c.prev->v); return 0; }
// a list reversed in place
struct N8 { struct N8 *next; int v; };
static void rev8(struct N8 **h) { struct N8 *p = 0, *c = *h; while (c) { struct N8 *n = c->next; c->next = p; p = c; c = n; } *h = p; }
static int main8(void) { struct N8 a = {0, 1}, b = {&a, 2}, c = {&b, 3}; struct N8 *h = &c; rev8(&h); printf("%d %d %d\n", h->v, h->next->v, h->next->next->v); return 0; }
int main(void) { return main1() | main2() | main3() | main4() | main5() | main6() | main7() | main8(); }
