#include <cstdio>
struct B { int z; }; struct S { int m; int k; int f() const { return m; } };
struct G { int S::*p() const { return &S::k; } int S::*p() { return &S::m; } int S::*r() & { return &S::m; } int S::*r() && { return &S::k; } }; int S::*ff(int x) { return x ? &S::m : &S::k; } typedef int (S::*PF)() const; struct Q { PF g() const { return &S::f; } int (S::*h() const)() const { return &S::f; } };
int main() { S s{1, 2}; const G cg{}; G g; const Q q{}; printf("%d %d %d %d %d %d %d\n", s.*cg.p(), s.*g.p(), s.*g.r(), s.*G().r(), s.*ff(0), (s.*q.g())(), (s.*q.h())()); }
