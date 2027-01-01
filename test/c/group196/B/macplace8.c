#define ID(x) x
#define CAST(p) (int)(p)
#define CP(p) (int)p
#define TO(t, p) (t)p
#define CI (int)
int f1(int *p) { return CAST(p); }
int f2(int *p) { return CP(p); }
int f3(int *p) { return TO(int, p); }
int f4(int *p) { return CI p; }
int f5(int *p) { return ID((int)p); }
int f6(int *p) { return (int)ID(p); }
int f7(int *p) { return TO(short, p); }
char *f8(int p) { return TO(char *, p); }
