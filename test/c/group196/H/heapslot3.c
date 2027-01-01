/* ... given to a releaser by the address, freed under a cast, copied into another block and cleared, moved from an empty slot, of a record inside the element, behind a pointer that moves on, and beside an element of another index */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; }; struct U { struct S in; int k; }; struct L { own char *k; struct L *next; };
static void xfree(char **p) { free(*p); *p = NULL; }
static void set(struct S *s, const char *x) { free(s->a); s->a = strdup(x); }
static void rel(struct L *p) { free(p->k); p->k = NULL; }
static int byaddr(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[1].a = strdup("x"); xfree(&v[1].a); xfree(&v[1].a); free(v); return 0; }
static int bycast(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[1].a = strdup("c"); puts(v[1].a); free((void *)v[1].a); free((void *)v[1].a); free(v); return 0; }
static int cleared(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; own struct S *w = calloc(2, sizeof *w); if (!w) { free(v); return 1; } v[0].a = strdup("w"); memcpy(w, v, 2 * sizeof *v); memset(v, 0, 2 * sizeof *v); v[0].a = strdup("v"); puts(v[0].a); puts(w[0].a); free(v[0].a); free(w[0].a); free(v); free(w); return 0; }
static int empty(void) { own struct S *v = calloc(3, sizeof *v); if (!v) return 1; v[0].a = move(v[1].a); v[2].a = strdup("e"); free(v[2].a); free(v); return 0; }
static int nested(void) { own struct U *v = calloc(2, sizeof *v); if (!v) return 1; v[1].in.a = strdup("in"); struct S t = move(v[1].in); puts(t.a); v[0].in = t; puts(v[0].in.a); free(v[0].in.a); free(v[1].in.a); free(v); return 0; }
static struct L two, one = { 0, 0, }, *head = &one;
static void walk(void) { struct L *p = head; const char *b = p->k; p = p->next; rel(p); puts(b); rel(head); }
static void all(void) { const char *last = "-"; for (struct L *p = head; p; p = p->next) { puts(last); last = p->k; } puts(last); }
static int moveson(void) { one.next = &two; one.k = strdup("one"); two.k = strdup("two"); all(); walk(); return 0; }
static int beside(void) { own struct S *v = calloc(3, sizeof *v); if (!v) return 1; v[0].a = strdup("b0"); for (int i = 1; i < 3; i++) set(&v[i], v[i - 1].a); puts(v[2].a); for (int i = 0; i < 3; i++) free(v[i].a); free(v); return 0; }
static void clear(struct S *v, int n) { for (int i = 0; i < n; i++) free(v[i].a); }
static int renamed(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[1].a = strdup("r"); for (int i = 0; i < 2; i++) free(v[i].a); own struct S *w = v; free(w); own struct S *x = calloc(2, sizeof *x); if (!x) return 1; x->a = strdup("s"); clear(x, 2); own struct S *y = x; free(y); return 0; }
int main(void) { return renamed() | byaddr() | bycast() | cleared() | empty() | nested() | moveson() | beside(); }
