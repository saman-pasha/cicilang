#define ID(x) x
#define RET(x) return x
#define RQ return q
#define Q q
#define PAR(x) (x)
int *q;
int f1(void) { RET(q); }
int f2(void) { RQ; }
int f3(void) { return Q; }
int f4(void) { return PAR(q); }
int f5(void) { return ID(q); }
int f6(void) { return ID(q) + 1; }
int f7(void) { return ID(q + 1); }
int f8(void) { RET(Q); }
int f9(void) { ID(RQ); }
int f10(void) { return RET(q); }
