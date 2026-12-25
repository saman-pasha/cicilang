// 1.6.214: clang's overloadable over records that a typedef alone names: the symbols by its name
#include <stdio.h>
typedef struct { int a; } Vec; typedef struct { int a; } Pt; typedef struct { int n; } *IP;
#define OV __attribute__((overloadable))
int OV f(Vec v) { return v.a + 1; } int OV f(Pt p) { return p.a + 2; } int OV f(const Vec *v) { return v->a + 3; }
extern int g1(Vec) __asm__("_Z1f3Vec"); extern int g2(Pt) __asm__("_Z1f2Pt"); extern int g3(const Vec *) __asm__("_Z1fPK3Vec");
int main(void) { Vec v = { 10 }; Pt p = { 20 }; printf("%d %d %d %d %d %d\n", f(v), f(p), f(&v), g1(v), g2(p), g3(&v)); return 0; }
