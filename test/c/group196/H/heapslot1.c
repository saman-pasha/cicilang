/* the own fields of the elements that a pointer reaches: freed by an index, a pointer to the element, a walking pointer, in a function that takes the array, twice, behind a holder */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; }; struct T { own struct S *v; int n; int cap; }; struct P { own struct S *in; }; struct Q { own struct S *in; int z; }; struct C { struct S *x, *y; struct S *tab; };
static int d5(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[1].a = strdup("x"); puts(v[1].a); free(v[1].a); free(v); return 0; }
static int d6(void) { own struct S *v = calloc(4, sizeof *v); if (!v) return 1; for (int i = 0; i < 4; i++) v[i].a = strdup("x"); for (int i = 0; i < 4; i++) puts(v[i].a); for (int i = 0; i < 4; i++) free(v[i].a); free(v); return 0; }
static int d8(void) { struct P p = { calloc(1, sizeof(struct S)) }; if (!p.in) return 1; p.in->a = strdup("x"); puts(p.in->a); free(p.in->a); free(p.in); return 0; }
static void rel_e2(struct S *v, int n) { for (int i = 0; i < n; i++) free(v[i].a); }
static int e2(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[1].a = strdup("x"); rel_e2(v, 2); free(v); return 0; }
static void rel_e3(struct S *s) { free(s->a); s->a = NULL; }
static int e3(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[1].a = strdup("x"); for (int i = 0; i < 2; i++) rel_e3(&v[i]); free(v); return 0; }
static int e4(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[1].a = strdup("x"); for (int i = 0; i < 2; i++) { struct S *s = &v[i]; free(s->a); s->a = NULL; } free(v); return 0; }
static void tfree_e7(struct T *t) { for (int i = 0; i < t->n; i++) free(t->v[i].a); free(t->v); t->v = NULL; }
static int e7(void) { struct T t = { calloc(2, sizeof(struct S)), 2, 2 }; if (!t.v) return 1; t.v[0].a = strdup("x"); tfree_e7(&t); return 0; }
static int e10(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[0].a = strdup("x"); free(v[0].a); free(v); return 0; }
static int h5(void) { struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[1].a = strdup("x"); free(v[1].a); free(v[1].a); free(v); return 0; }
static int k1(void) { own struct S *v = malloc(4 * sizeof *v); if (!v) return 1; for (int i = 0; i < 4; i++) { v[i].a = strdup("x"); v[i].n = i; if (!v[i].a) { for (int j = 0; j < i; j++) free(v[j].a); free(v); return 1; } } for (int i = 0; i < 4; i++) { printf("%s%d", v[i].a, v[i].n); free(v[i].a); } free(v); puts(""); return 0; }
static int k2(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[0].a = malloc(8); if (!v[0].a) { free(v); return 1; } strcpy(v[0].a, "hey"); v[1].a = strdup(v[0].a); if (v[1].a == NULL) { free(v[0].a); free(v); return 1; } puts(v[1].a); free(v[0].a); free(v[1].a); free(v); return 0; }
static void tab_free_k3(own struct S *v, int n) { if (!v) return; for (int i = 0; i < n; i++) free(v[i].a); free(v); }
static int k3(void) { own struct S *v = calloc(3, sizeof *v); if (!v) return 1; for (int i = 0; i < 3; i++) v[i].a = strdup("q"); tab_free_k3(v, 3); return 0; }
static void t_init_k4(struct T *t, int n) { t->v = calloc((size_t)n, sizeof *t->v); t->n = t->v ? n : 0; } static void t_set_k4(struct T *t, int i, const char *s) { free(t->v[i].a); t->v[i].a = strdup(s); } static void t_put_k4(const struct T *t, int i) { puts(t->v[i].a ? t->v[i].a : "-"); } static void t_free_k4(struct T *t) { for (int i = 0; i < t->n; i++) free(t->v[i].a); free(t->v); t->v = NULL; t->n = 0; }
static int k4(void) { struct T t = {0}; t_init_k4(&t, 3); t_set_k4(&t, 0, "a"); t_set_k4(&t, 0, "bb"); t_set_k4(&t, 2, "c"); for (int i = 0; i < t.n; i++) t_put_k4(&t, i); t_free_k4(&t); return 0; }
static int k5(void) { own struct S *v = calloc(3, sizeof *v); if (!v) return 1; for (int i = 0; i < 3; i++) { struct S *s = &v[i]; s->a = strdup("z"); s->n = i; } for (struct S *s = v; s < v + 3; s++) { puts(s->a); free(s->a); s->a = NULL; } free(v); return 0; }
static int l1(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[0].a = strdup("abc"); v[1].a = strdup("k"); const char *p = v[0].a; free(v[1].a); puts(p); free(v[0].a); free(v); return 0; }
static void rel_l2(struct S *s) { free(s->a); s->a = NULL; }
static int l2(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[0].a = strdup("abc"); v[1].a = strdup("k"); const char *p = v[0].a; rel_l2(&v[1]); puts(p); rel_l2(&v[0]); free(v); return 0; }
static void set_l3(struct S *s, const char *x) { free(s->a); s->a = strdup(x); }
static int l3(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[0].a = strdup("abc"); set_l3(&v[1], v[0].a); puts(v[1].a); free(v[0].a); free(v[1].a); free(v); return 0; }
static void show_l6(const struct S *s) { puts(s->a); } static void cnt_l6(struct S *s) { s->n++; }
static int l6(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[0].a = strdup("abc"); const char *p = v[0].a; show_l6(&v[0]); cnt_l6(&v[0]); cnt_l6(v); puts(p); free(v[0].a); free(v); return 0; }
static int m2(void) { own struct S *v = calloc(4, sizeof *v); if (!v) return 1; for (int i = 0; i < 4; i++) v[i].a = strdup("w"); free(v[3].a); v[3].a = NULL; for (int i = 0; i < 4; i++) if (v[i].a) { puts(v[i].a); free(v[i].a); } free(v); return 0; }
static int m3(void) { own struct Q *v = calloc(2, sizeof *v); if (!v) return 1; for (int i = 0; i < 2; i++) { v[i].in = calloc(1, sizeof(struct S)); if (v[i].in) v[i].in->a = strdup("deep"); } for (int i = 0; i < 2; i++) { if (v[i].in) { puts(v[i].in->a); free(v[i].in->a); } free(v[i].in); } free(v); return 0; }
static int x5(void) { own struct S *v = calloc(3, sizeof *v); if (!v) return 1; for (int i = 0; i < 3; i++) v[i].a = strdup("x"); free(v[0].a); v[0].a = strdup("n"); free(v[0].a); free(v[1].a); free(v[2].a); free(v); return 0; }
static int x6(void) { own struct S *v = calloc(2, sizeof *v); if (!v) return 1; v[0].a = malloc(4); if (!v[0].a) v[0].a = strdup("alt"); free(v[0].a); free(v); return 0; }
int main(void) { return d5() | d6() | d8() | e2() | e3() | e4() | e7() | e10() | h5() | k1() | k2() | k3() | k4() | k5() | l1() | l2() | l3() | l6() | m2() | m3() | x5() | x6(); }
