#define ID(x) x
#define DEREF(p) *p
#define DP *p
#define MEM(p) p->y
#define Y y
#define DOT(s, f) s.f
struct S { int z; } s;
int f1(int p) { return DEREF(p); }
int f2(int p) { return DP; }
int f3(int p) { return ID(*p); }
int f4(int p) { return *ID(p); }
int f5(struct S *p) { return MEM(p); }
int f6(struct S *p) { return s.Y; }
int f7(struct S *p) { return DOT(s, y); }
int f8(struct S *p) { return ID(s.y); }
int f9(struct S *p) { return DOT(p, z); }
int f10(int p) { return MEM(p); }
int f11(int p) { return DEREF(p + 1); }
