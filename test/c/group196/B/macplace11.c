#define ID(x) x
#define NUL ((void *)0)
#define V v
#define SETV(a) a = v
#define SET(a, b) a = b
#define RET(x) return x
#define RV return v
void *v; float *fp;
int f1(void) { ID(int a = NUL); return a; }
int f2(void) { ID(int a = v); return a; }
int f3(int a) { ID(a = v); return a; }
int f4(int a) { ID(a = V); return a; }
int f5(int a) { ID(SETV(a)); return a; }
int f6(int a) { ID(SET(a, v)); return a; }
int f7(void) { RET(v); }
int f8(void) { RET(V); }
int f9(void) { ID(RV); }
int f10(void) { return ID(v); }
int *f11(void) { return ID(fp); }
int *f12(void) { RET(fp); }
int *f13(int *q) { ID(q = fp); return q; }
int *f14(int *q) { SET(q, fp); return q; }
int g(int);
int f15(void) { return ID(g(v)); }
int f16(void) { return g(ID(v)); }
int f17(void) { return g(V); }
