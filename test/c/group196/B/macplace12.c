#define ID(x) x
#define RET(x) return x
#define ADR(x) &x
#define A(x) (x)
int i; int *q; char *c;
int *f1(void) { return ID(i); }
int *f2(void) { RET(i); }
int f3(void) { return ID(&i); }
int f4(void) { return ADR(i); }
int f5(void) { RET(A(q)); }
int f6(void) { RET(A(q) + 1); }
int f7(void) { return A(q) + 1; }
int f8(void) { return 1 + A(q); }
int f9(void) { RET(1 + A(q)); }
int f10(void) { RET(q + 1); }
int f11(int a) { ID(a = A(q)); return a; }
int f12(int a) { ID(a = 1 + A(q)); return a; }
int f13(int a) { ID(a = 1 + q); return a; }
int f14(int a) { ID(a = A(q) + 1); return a; }
