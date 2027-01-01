#define ID(x) x
#define NUL ((void *)0)
#define PV int *pv = 3
#define DECLP(n) int n = q
#define DECLV(v) int nv = v
int *q;
int f1(void) { int a = NUL; return a; }
int f2(void) { PV; return 0; }
int f3(void) { DECLP(z); return z; }
int f4(void) { DECLV(q); return nv; }
int f5(void) { int ID(w) = q; return w; }
int f6(void) { ID(int w = q); return w; }
int f7(void) { ID(ID(int w = q)); return w; }
