#define ID(x) x
int *q; int i; struct S { int a; struct S *n; } s, *sp; long l;
int f1(int *p) { return ID(q + i); }
int f2(int *p) { return ID(p[1] == q); }
int f2a(int *p) { return ID(p == l); }
int f2b(int *p) { return ID(p + 1 == l); }
int f2c(int *p) { return ID(&i == l); }
int f3(int *p) { return ID(*i); }
int f3a(int *p) { return ID(*(i)); }
int f3b(int *p) { return ID(*s.a); }
int f3c(int *p) { return ID(*(s).a); }
int f4(int *p) { return ID(s.n.a); }
int f5(int *p) { return ID(sp->n->z); }
int f5a(int *p) { return ID(s.z); }
int f5b(int *p) { return ID((s).z); }
int f6(int *p) { return ID(s + 1); }
int f6a(int *p) { return ID(s.a + s); }
int f6b(int *p) { return ID((s) + 1); }
int f7(int *p) { ID(int a = q + 1); return 0; }
int f7a(int *p) { ID(int b = q); return 0; }
int f8(int *p) { ID(i = q + 1); return ID(&i); }
