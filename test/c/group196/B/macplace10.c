#define ID(x) x
#define CP(p) (int)p
#define RET(x) return x;
#define Q p
#define INT int
int f1(int *p) { return ID(CP(p)); }
int f2(int *p) { RET((int)p) }
int f3(int *p) { return ID(ID((int)p)); }
int f4(int *p) { return ID((INT)p); }
int f5(int *p) { return ID((int)Q); }
int f6(int *p) { return ID(3 + (int)Q + 1); }
int f7(int *p) { return ID(ID((int))p); }
