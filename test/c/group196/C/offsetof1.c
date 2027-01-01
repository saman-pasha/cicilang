/* cicilang 1.6.214: the errors of offsetof: a member that is not there, a type that is no record or array, a bit-field, an incomplete one, in a body, a constant and a macro */
struct S { int a; struct { int x; int v[3]; } in; int f : 3; }; struct Fwd; typedef int I;
int f2(void) { return __builtin_offsetof(int, b); }
int f3(void) { return __builtin_offsetof(struct S, in.y); }
int f4(void) { return __builtin_offsetof(struct S, a.y); }
int f5(void) { return __builtin_offsetof(struct S, a[1]); }
int f6(void) { return __builtin_offsetof(struct S, f); }
int f7(void) { return __builtin_offsetof(struct Fwd, a); }
int f8(void) { return __builtin_offsetof(struct S, in.v[2]) + __builtin_offsetof(struct S, in.v[7]); }
int f9(void) { return __builtin_offsetof(I, a); }
int g1 = __builtin_offsetof(struct S, zz);
enum { E = __builtin_offsetof(struct S, zz) };
int g2[__builtin_offsetof(struct S, zz)];
_Static_assert(__builtin_offsetof(struct S, zz) == 0, "x");
typedef struct { int count; union { int u; struct { char deep : 2; int d2; }; }; } TT;
int h1(void) { return __builtin_offsetof(TT, cout); }
int h2(void) { return __builtin_offsetof(TT, deep) + __builtin_offsetof(TT, d2) + __builtin_offsetof(TT, u); }
#define OFF(t, m) __builtin_offsetof(t, m)
int h3(void) { return OFF(TT, nope); }
int h4(int i) { return __builtin_offsetof(struct S, in.v[i]); }
