#define ID(x) x
#define CALL(f, x) f(x)
#define G(x) g(x)
#define GQ g(q)
#define Q q
int *q;
int g(int);
int f1(void) { return CALL(g, q); }
int f2(void) { return G(q); }
int f3(void) { return GQ; }
int f4(void) { return g(Q); }
int f5(void) { return ID(g(q)); }
int f6(void) { return g(ID(q)); }
int f7(void) { return G(1, 2); }
int f9(void) { return G((1, 2)); }
