/* ... parameters of void, an empty enumeration, a typedef's initializer, a flexible array member, a record of its own type, an enumeration that is never completed (1.6.196) */
int f6(void, int);
int f7(void x);
int f8(int, void);
int f9(void *, ...);
int f10(...);
int f11(const void);
int f15(void, ...);
typedef void V; int f16(V);
int f17(V x, int);
enum E1 { };
typedef int T2 = 3;
void g(void) { typedef int T3 = 3; enum Q; enum Q q; }
struct S1 { int a[]; int b; };
struct S4 { int k; struct S4 x; int y; } v;
union U { union U a[2]; };
struct I; struct S5 { struct I x; struct I y[2]; };
enum E3 { A, A };
int sums(struct S4 *p) { return p->y + p->x + v.k; }
int last(void) { return zz; }
