/* a local's address stored through a pointer that a call, a member, a cast or two roads give, and into new memory */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
// a store through a call's result: the object that outlives the function holds a dead local's address
struct S1 { int *p; int n; };
static struct S1 g1;
static struct S1 *get1(void) { return &g1; }
static void put1(void) { int x = 41; x++; get1()->p = &x; }
static int clobber1(void) { volatile int a[16]; for (int i = 0; i < 16; i++) a[i] = 7; return a[3]; }
static int main1(void) { put1(); int c = clobber1(); printf("%d %d\n", *g1.p == 42, c); return 0; }
// the same through a call that answers its argument, in the caller's own local read after its block
struct S2 { int *p; int n; };
static struct S2 *id_2(struct S2 *s) { return s; }
static int clobber2(void) { volatile int a[16]; for (int i = 0; i < 16; i++) a[i] = 7; return a[3]; }
static struct S2 make2(void) { struct S2 s = {0, 1}; int x = 42; id_2(&s)->p = &x; return s; }
static int main2(void) { struct S2 s = make2(); int c = clobber2(); printf("%d %d\n", *s.p == 42, c); return 0; }
// a store through a pointer member, s.p->q = &x: the record says refused since 0.290
struct In3 { int *q; };
struct S3 { struct In3 *p; };
static struct In3 gi3;
static void put3(void) { struct S3 s = { &gi3 }; int x = 42; s.p->q = &x; }
static int main3(void) { put3(); printf("%d\n", gi3.q != 0); return 0; }
// the same where the slot's object is a parameter's
struct In4 { int *q; };
struct S4 { struct In4 *p; };
static void put4(struct S4 *s) { int x = 42; s->p->q = &x; }
static int main4(void) { struct In4 i = {0}; struct S4 s = { &i }; put4(&s); printf("%d\n", i.q != 0); return 0; }
// a local pointer whose type is not the borrowed local's: a store through it is not followed
struct In5 { int *q; };
struct S5 { struct In5 in; int n; };
static struct S5 make5(void) {
    struct S5 s = { {0}, 1 };
    struct In5 *i = (struct In5 *)&s;
    int x = 42;
    i->q = &x;
    return s;
}
static int clobber5(void) { volatile int a[16]; for (int i = 0; i < 16; i++) a[i] = 7; return a[3]; }
static int main5(void) { struct S5 s = make5(); int c = clobber5(); printf("%d %d\n", *s.in.q == 42, c); return 0; }
// a pointer that the function computes and then writes again is not followed: a dead local's address leaves
struct H6 { int *p, *q; };
static void put6(struct H6 *h, int c) { int x = 42; int **slot = &h->p; if (c) slot = &h->q; *slot = &x; }
static int clobber6(void) { volatile int a[16]; for (int i = 0; i < 16; i++) a[i] = 7; return a[3]; }
static int main6(void) { int argc = 9; char **argv = 0; struct H6 h = {0, 0}; put6(&h, argc > 5); int c = clobber6(); printf("%d %d\n", *h.p == 42, c); (void)argv; return 0; }
// a store through an own pointer's pointee: the block leaves the function with a dead local's address in it
struct B7 { int *q; int n; };
static own struct B7 *make7(void) {
    own struct B7 *b = (struct B7 *)calloc(1, sizeof(struct B7));
    int x = 42;
    if (b) b->q = &x;
    return b;
}
static int clobber7(void) { volatile int a[16]; for (int i = 0; i < 16; i++) a[i] = 7; return a[3]; }
static int main7(void) { own struct B7 *b = make7(); if (!b) return 1; int c = clobber7(); printf("%d %d\n", *b->q == 42, c); free(b); return 0; }
// the same through a plain pointer of new memory
struct B8 { int *q; int n; };
static int clobber8(void) { volatile int a[16]; for (int i = 0; i < 16; i++) a[i] = 7; return a[3]; }
static int main8(void) {
    struct B8 *b = calloc(1, sizeof *b);
    if (!b) return 1;
    { int x = 42; b->q = &x; }
    { int y = clobber8(); printf("%d %d\n", *b->q == 42, y); }
    free(b);
    return 0;
}
struct B9 { int *q; int n; };
static struct B9 *make9(void) { struct B9 *b = malloc(sizeof *b); int x = 42; if (b) b->q = &x; return b; }
static int main9(void) { struct B9 *b = make9(); if (!b) return 1; printf("%d\n", *b->q); free(b); return 0; }
int main(void) { return main1() | main2() | main3() | main4() | main5() | main6() | main7() | main8() | main9(); }
