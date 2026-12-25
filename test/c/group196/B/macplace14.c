#define ID(x) x
#define DOT(s, f) s.f
#define AR(p, f) p->f
#define ZZ z
struct S { int z; } s;
int f1(struct S *p) { return ID(p.z); }
int f2(struct S *p) { return ID(DOT(p, z)); }
int f3(struct S *p) { return AR(s, z); }
int f4(struct S *p) { return ID(s->z); }
int f5(struct S *p) { return ID(AR(p, w)); }
int f6(struct S *p) { return AR(p, ID(w)); }
int f7(int p) { return ID(p->z); }
int f8(int p) { return ID(AR(p, z)); }
int f9(int p) { return ID(p.z); }
