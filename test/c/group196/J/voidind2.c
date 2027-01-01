// ... of a conditional of two pointers that misfit, whose type is a pointer to void
struct S { int a; };
int f0(int p, struct S *s, int *q) { __auto_type x = (p ? s : q); return x == 0; }
int f1(int p, struct S *s, int *q) { return sizeof *(p ? s : q); }
int f2(int p, char *s, int *q) { return *(p ? s : q); }
int f3(int p, char *s, int *q) { return (p ? s : q)[1]; }
int *f4(int p, struct S *s, int *q) { int *r = (p ? s : q); return r; }
int *f5(int p, void *s, int *q) { int *r = (p ? q : s); return (r = p ? s : q); }
int f6(int p, void *s, int *q, const int *c, volatile int *v) { *(p ? q : c) = 1; return *(p ? q : s) + *(p ? q : c) + *(p ? v : c); }
int f7(int p, struct S *s, int *q) { return (p ? s : q)->a; }
int f8(int p, struct S *s, int *q) { return (*(p ? s : q)).a; }
int f9(int p, struct S *s, struct S *q) { return (*(p ? s : q)).a + (p ? s : 0)->a + (p ? s : (void *)0)->a; }
