/* a function that fills a struct and says by its result whether it did: the road of failure holds nothing */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct S { own char *a; int n; }; struct T { own struct S *v; int n; };
static int init_st1(struct T *t, int n) { t->v = calloc((size_t)n, sizeof *t->v); t->n = t->v ? n : 0; return t->v != NULL; } 
static int st1(void) { struct T t; if (!init_st1(&t, 2)) return 1; free(t.v); return 0; }
static int init_st2(struct T *t, int n) { t->v = calloc((size_t)n, sizeof *t->v); if (!t->v) return -1; t->n = n; return 0; } 
static int st2(void) { struct T t; if (init_st2(&t, 2) < 0) return 1; puts("ok"); free(t.v); return 0; }
static int dup_st3(struct S *s, const char *x) { s->a = strdup(x); return s->a ? 0 : -1; } 
static int st3(void) { struct S a, b; if (dup_st3(&a, "x")) return 1; if (dup_st3(&b, "y") != 0) { free(a.a); return 1; } puts(a.a); free(a.a); free(b.a); return 0; }
static int init_st7(struct T *t, int n) { t->v = calloc((size_t)n, sizeof *t->v); if (!t->v) return -1; t->n = n; return 0; } 
static int st7(void) { struct T t; int r = init_st7(&t, 2); if (r != 0) return 1; free(t.v); return 0; }
static int dup_st8(struct S *s, const char *x) { s->a = strdup(x); return s->a ? 0 : -1; } 
static int st8(void) { struct S a, b; int r; r = dup_st8(&a, "x"); if (r) return 1; r = dup_st8(&b, "y"); if (r != 0) { free(a.a); return 1; } puts(a.a); free(a.a); free(b.a); return 0; }
int main(void) { return st1() | st2() | st3() | st7() | st8(); }
