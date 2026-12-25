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
struct R { own char *a; own char *b; int p; };
static void done(struct R *c) { free(c->a); free(c->b); c->a = NULL; c->b = NULL; }
static int fill_rl1(struct R *r, const char *x) { int rc = -1; r->a = r->b = NULL; r->a = strdup(x); if (!r->a) goto out; r->b = strdup("b"); if (!r->b) { free(r->a); r->a = NULL; goto out; } rc = 0; out: return rc; } 
static int rl1(void) { struct R r; if (fill_rl1(&r, "x") != 0) return 1; puts(r.a); free(r.a); free(r.b); return 0; }
static int fill_ro3(struct R *r, const char *x) { int rc = -1; r->a = r->b = NULL; for (int i = 0; i < 2; i++) { if (x[i] == 'q') goto out; if (i) { free(r->a); r->a = strdup(x); if (!r->a) goto out; } } rc = r->a ? 0 : -1; out: if (rc) done(r); return rc; } 
static int ro3(void) { struct R r; if (fill_ro3(&r, "x")) return 1; puts(r.a); done(&r); return 0; }
static int fill_w(struct S *o, const char *x) { int rc = -1; o->a = strdup(x); if (o->a) rc = 0; return rc; }
static int wrap(struct S *o, const char *x) { return fill_w(o, x); }
static int more(struct S *o, const char *x) { int rc = wrap(o, x); if (rc != 0) return rc; o->n = 3; return 0; }
static int w1(void) { struct S p; if (wrap(&p, "w")) return 1; puts(p.a); free(p.a); struct S q; if (more(&q, "m") < 0) return 1; puts(q.a); free(q.a); return 0; }
int main(void) { return w1() | rl1() | ro3() | st1() | st2() | st3() | st7() | st8(); }
