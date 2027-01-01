/* ... moved, grown, sorted, filled by asprintf, taken whole and stored whole, of static storage, of a plain pointer */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; }; struct T { own struct S *v; int n; int cap; }; struct P { own struct S *in; }; struct Q { own struct S *in; int z; }; struct C { struct S *x, *y; struct S *tab; };
static int e5(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[0].a = strdup("x"); own char *t = move(v[0].a); puts(t); free(t); free(v); return 0; }
static int e13(void) { struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[1].a = strdup("x"); puts(v[1].a); free(v[1].a); free(v); return 0; }
static int k8(void) { own struct S *v = calloc(3, sizeof *v); if (!v) return 1; v[0].a = strdup("a"); v[1].a = strdup("b"); own char *t = move(v[0].a); v[0].a = move(v[1].a); v[1].a = move(t); puts(v[0].a); puts(v[1].a); for (int i = 0; i < 3; i++) free(v[i].a); free(v); return 0; }
static int m4(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[0].a = strdup("ab"); v[0].a = realloc(v[0].a, 16); if (v[0].a) { strcat(v[0].a, "cd"); puts(v[0].a); } free(v[0].a); free(v); return 0; }
static int m6(void) { struct S *v = calloc(2, sizeof *v); if (!v) return 1; for (int i = 0; i < 2; i++) v[i].a = strdup("pl"); for (int i = 0; i < 2; i++) { puts(v[i].a); free(v[i].a); } free(v); return 0; }
static int cmp_m7(const void *x, const void *y) { return strcmp(((const struct S *)x)->a, ((const struct S *)y)->a); }
static int m7(void) { own struct S *v = calloc(3, sizeof *v); if (!v) return 1; v[0].a = strdup("c"); v[1].a = strdup("a"); v[2].a = strdup("b"); qsort(v, 3, sizeof *v, cmp_m7); for (int i = 0; i < 3; i++) { puts(v[i].a); free(v[i].a); } free(v); return 0; }
static int m9(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; if (asprintf(&v[1].a, "%d", 42) < 0) { free(v); return 1; } puts(v[1].a); free(v[1].a); free(v); return 0; }
static struct S tab_o1[4]; static struct S *find_o1(int i) { return &tab_o1[i]; }
static int o1(void) { tab_o1[1].a = strdup("g"); struct S *s = find_o1(1); puts(s->a); free(s->a); s->a = NULL; return 0; }
static own struct S *tab_o2;
static int o2(void) { tab_o2 = calloc(3, sizeof *tab_o2); if (!tab_o2) return 1; tab_o2[1].a = strdup("g"); puts(tab_o2[1].a); free(tab_o2[1].a); free(tab_o2); tab_o2 = NULL; return 0; }
static int o3(void) { struct S s = { strdup("m"), 1 }; struct Q q = { calloc(1, sizeof(struct S)), 2 }; if (!q.in) { free(s.a); return 1; } q.in->a = strdup("n"); const char *b = q.in->a; free(s.a); puts(b); free(q.in->a); free(q.in); return 0; }
static int o4(void) { own struct S *v = calloc(2, sizeof *v); own struct S *w = calloc(2, sizeof *w); if (!v || !w) { free(v); free(w); return 1; } v[0].a = strdup("v"); w[0].a = strdup("w"); const char *b = v[0].a; free(w[0].a); puts(b); free(v[0].a); free(v); free(w); return 0; }
static int p3(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; struct S t = { strdup("t"), 1 }; v[1] = t; puts(v[1].a); free(v[1].a); free(v); return 0; }
static void push_p5(struct T *t, const char *s) { if (t->n == t->cap) { int c = t->cap ? 2 * t->cap : 2; own struct S *w = realloc(t->v, (size_t)c * sizeof *w); if (!w) return; t->v = w; t->cap = c; } t->v[t->n].a = strdup(s); t->v[t->n].n = t->n; t->n++; } static void clear_p5(struct T *t) { while (t->n > 0) free(t->v[--t->n].a); free(t->v); t->v = NULL; t->cap = 0; }
static int p5(void) { struct T t = {0}; char b[8]; for (int i = 0; i < 5; i++) { snprintf(b, sizeof b, "s%d", i); push_p5(&t, b); } for (int i = 0; i < t.n; i++) puts(t.v[i].a); clear_p5(&t); return 0; }
static void rem_p6(struct T *t, int i) { free(t->v[i].a); t->v[i].a = move(t->v[t->n - 1].a); t->n--; }
static int p6(void) { struct T t = { calloc(3, sizeof(struct S)), 3, 3 }; if (!t.v) return 1; for (int i = 0; i < 3; i++) t.v[i].a = strdup("r"); rem_p6(&t, 0); rem_p6(&t, 1); for (int i = 0; i < 3; i++) free(t.v[i].a); free(t.v); return 0; }
static struct S mk_p7(void) { struct S s = { strdup("mk"), 1 }; return s; }
static int p7(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[0] = mk_p7(); puts(v[0].a); free(v[0].a); free(v); return 0; }
static struct S pop_q5(struct T *t) { struct S x = t->v[t->n - 1]; t->n--; return x; }
static int q5(void) { struct T t = { calloc(2, sizeof(struct S)), 2, 2 }; if (!t.v) return 1; t.v[1].a = strdup("x"); struct S y = pop_q5(&t); free(y.a); free(t.v); return 0; }
static int r1(void) { own struct S *v = calloc(3, sizeof *v); if (!v) return 1; v[0].a = strdup("a"); v[1].a = strdup("b"); struct S t = move(v[0]); v[0] = move(v[1]); v[1] = t; puts(v[0].a); puts(v[1].a); struct S z = {0}; v[2] = z; v[2] = z; for (int i = 0; i < 3; i++) free(v[i].a); free(v); return 0; }
static void eat_r2(struct S s) { puts(s.a ? s.a : "-"); free(s.a); } static struct S pop_r2(struct T *t) { t->n--; return move(t->v[t->n]); }
static int r2(void) { struct T t = { calloc(3, sizeof(struct S)), 3, 3 }; if (!t.v) return 1; t.v[2].a = strdup("last"); t.v[1].a = strdup("mid"); eat_r2(pop_r2(&t)); struct S y = pop_r2(&t); eat_r2(y); for (int i = 0; i < 3; i++) free(t.v[i].a); free(t.v); return 0; }
static int r8(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[0].a = strdup("x"); own struct S *w = calloc(4, sizeof *w); if (!w) { free(v[0].a); free(v); return 1; } memcpy(w, v, 2 * sizeof *v); free(v); v = w; puts(v[0].a); for (int i = 0; i < 4; i++) free(v[i].a); free(v); return 0; }
static struct S mk_s1(void) { struct S s = { strdup("mk"), 1 }; return s; } static void fill_s1(struct S *v, int n) { for (int i = 0; i < n; i++) v[i] = mk_s1(); } static void drop_s1(struct S *v, int n) { for (int i = 0; i < n; i++) { free(v[i].a); v[i].a = NULL; } }
static int s1(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; fill_s1(v, 2); puts(v[1].a); drop_s1(v, 2); free(v); return 0; }
static int s2(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[0] = (struct S){ strdup("lit"), 2 }; v[1] = (struct S){ .n = 3 }; puts(v[0].a); free(v[0].a); free(v); return 0; }
static void f_u2(struct C *c) { char *b = c->x->a; free(c->y->a); c->y->a = NULL; puts(b); }
static int u2(void) { struct S s = { strdup("m"), 1 }, t = {0}; struct C c = { &s, &t, 0 }; f_u2(&c); free(s.a); return 0; }
static void f_u4(struct S *p, int n) { while (n-- > 0) { char *b = p->a; if (b) puts(b); free(p->a); p->a = NULL; p++; } }
static int u4(void) { struct S s[2] = { { strdup("k"), 1 }, { strdup("m"), 1 } }; f_u4(s, 2); return 0; }
static int u5(void) { struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[0].a = strdup("o"); char *b = v[0].a; struct S *w = calloc(2, sizeof *w); if (!w) { free(v[0].a); free(v); return 1; } w[0].a = v[0].a; free(v); v = w; puts(b); free(v[0].a); free(v); return 0; }
static int x3(void) { int c = 2; own struct S *v = calloc(2, sizeof *v); if (!v) return 1; if (c > 1) v[0].a = strdup("x"); v[1].a = strdup("y"); free(v[1].a); if (c > 1) free(v[0].a); free(v); return 0; }
int main(void) { return e5() | e13() | k8() | m4() | m6() | m7() | m9() | o1() | o2() | o3() | o4() | p3() | p5() | p6() | p7() | q5() | r1() | r2() | r8() | s1() | s2() | u2() | u4() | u5() | x3(); }
