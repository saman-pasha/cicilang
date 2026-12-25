#define ID(x) x
#define ADD(a, b) ((a) + (b))
#define PLUS +
#define ADDP(a) (a) + p
struct S { int z; } s;
int f1(int *p) { return *ADD(p, p); }
int f2(int *p) { return *(p PLUS p); }
int f3(int *p) { return *ID(p + p); }
int f4(int *p) { return *ADDP(p); }
int f5(int *p) { return s PLUS 1; }
int f6(int *p) { return ID(s) + 1; }
int f7(int *p) { return ADD(s, 1); }
int f8(int *p) { return s % ID(3); }
int f9(int *p) { return -ID(s); }
#define NEG(x) -x
#define NOT !
int f10(int *p) { return NEG(s); }
int f11(int *p) { return NOT s; }
