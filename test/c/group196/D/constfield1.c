struct S { int a; const int b; }; struct R { struct S s; int k; }; const struct S cs; struct Q { const int a[2]; };
void f5(struct S *p, struct S *q) { *p = *q; p->b = 3; }
void f6(struct R *p, struct R *q) { *p = *q; p->s = q->s; }
void f7(struct Q *p, struct Q *q) { *p = *q; }
void f8(struct S p, struct S q) { p = q; p = cs; }
