#define ID(x) x
#define CMP(a, b) ((a) == (b))
#define LT(a, b) a < b
#define EQ ==
int f1(int *p, long l) { return CMP(p, l); }
int f2(int *p, long l) { return LT(p, l); }
int f3(int *p, long l) { return p EQ l; }
int f4(int *p, long l) { return ID(p == l); }
int f5(int *p, long l) { return ID(p) == l; }
int f6(int *p, float *l) { return CMP(p, l); }
int f7(int *p, float *l) { return LT(p, l); }
int f8(int *p, float *l) { return ID(CMP(p, l)); }
