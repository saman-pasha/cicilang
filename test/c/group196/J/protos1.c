// a block's prototypes: a struct that its list alone declares, and one that is not whole, which nothing calls
struct P { int a; };
int f1(void) { int a1(struct I i); int (*p)(struct J j); extern int b1(struct K *k, struct L l); (void)p; struct I x1(void); return 0; }
int f2(void) { extern int g(struct P p); return g((struct P){1}); }
int f3(int c) { struct M; int a3(struct M *m); if (c) { struct N *n = 0; int b3(struct N *q); int d3(enum E e, union U *u); (void)n; } for (int i = 0; i < c; i++) { typedef int F(struct O *); int k3(struct N *); } return 0; }
int f4(struct Q *q) { int a4(struct Q *q); { int b4(struct Q *q, struct R *r, struct R *s); } switch (*(int *)q) { default: { int h4(struct S *); } } return 0; }
struct S; int f5(void) { int a5(struct S *s); int b5(struct P); return 0; }
