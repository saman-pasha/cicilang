// 1.6.214: ordinary uses of records that a typedef alone names, a header of them among them
#include <stdio.h>
#include <stddef.h>
#include <stdlib.h>
#include <string.h>
#include "tdrec3_h.h"
#include "tdrec3_h.h"
Box unit = { { 0, 0 }, { 1, 1 }, .id = 3 };
int area(const Box *b) { return (int)((b->max.x - b->min.x) * (b->max.y - b->min.y)); }
typedef struct { int a; } T; struct T { int a, b; }; typedef T T;
typedef struct { struct Later *next; int v; } Head; struct Later { Head h; int w; };
typedef struct { unsigned a : 3, b : 5; char tail[]; } Flex; typedef struct __attribute__((packed)) { char c; int i; } Pk; typedef struct { char c; int i; } __attribute__((aligned(16))) Al; typedef const struct { int k; } CK; typedef struct { int n; } Arr[3];
typedef struct { int (*cb)(void *); void *arg; } Hook; static int call(Hook h) { return h.cb(h.arg); } static int inc(void *p) { return ++*(int *)p; }
int one(void) { typedef struct { int p; } L; L l = { 5 }; { typedef struct { int p, q; } L; L m = { 1, 2 }; l.p += m.q + (int)sizeof(L); } return l.p + (int)sizeof(L); }
int two(void) { typedef struct { char c[7]; } L; L l = { "ab" }; L *q = &l; return (int)sizeof *q + q->c[1]; }
static T mk(int a) { T t; t.a = a; return t; } static int sum(T a, struct T b) { return a.a * 100 + b.a * 10 + b.b; }
int cmp(const void *a, const void *b) { const Vec2 *p = a, *q = b; return (p->x > q->x) - (p->x < q->x); }
int main(void) {
  BoxRef r = &unit; Color c = { .rgba = 0x01020304 }; T t = { 4 }; struct T u = { 5, 6 }; Head h = { 0 }; struct Later la = { { 0, 1 }, 2 }; h.next = &la; int n = 4; Hook k = { inc, &n }; Arr arr = { { 1 }, { 2 }, { 3 } }; CK ck = { 9 };
  printf("%d %d %d %d %d\n", area(r), r->id, c.c.a + c.c.r, sum(t, u), h.next->h.v + h.next->w); printf("%d %d %d\n", one(), two(), call(k) + n);
  printf("%zu %zu %zu %zu %zu %zu\n", sizeof(Pk), _Alignof(Al), offsetof(Box, id), offsetof(Pk, i), sizeof(Flex), sizeof(Arr)); Vec2 vs[] = { { 3, 1 }, { 1, 2 }, vec2(2, 3) }; qsort(vs, 3, sizeof *vs, cmp); printf("%g %g %g %d %d\n", vs[0].x, vs[1].y, vs[2].x, arr[2].n, ck.k);
  Vec2 *p = malloc(sizeof(Vec2)); *p = vs[1]; Vec2 w = *p; free(p); T v = mk(8), *pv = &v; t = *pv; __typeof__(t) z = t; printf("%g %d %d %s\n", w.x, t.a, z.a, _Generic(u, T: "T", struct T: "struct T")); Flex *f = malloc(sizeof *f + 4); f->a = 9; strcpy(f->tail, "xyz"); printf("%d %s\n", f->a, f->tail); free(f); return 0; }
