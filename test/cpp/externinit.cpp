// extern definitions that the run time makes and clang++'s warning of each that is not const (1.6.172): a scalar, an array, a const
// volatile one and two const declarators, which have no warning, a namespace's and a class's over a constructor
#include <cstdio>
int f() { return 6; }
extern int e2 = f();
extern int e3 = 5;
extern int e4[2] = {1, f()};
extern const volatile int cv = f();
extern const int c5 = f(), c6 = 2;
namespace n { extern int e7 = f() + 1; }
struct S { int v; S(int a) : v(a + f()) {} };
extern S es(3);
int main() { printf("%d %d %d %d %d %d %d %d\n", e2, e3, e4[1], cv, c5, c6, n::e7, es.v); }
