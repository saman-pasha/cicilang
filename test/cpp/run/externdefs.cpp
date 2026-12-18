// extern definitions whose initializers the run time makes (1.6.172): a scalar, a record, an array, a class over a constructor and
// with a destructor, a namespace's, and a pointer to one -- each an object of external linkage made before main
#include <cstdio>
int f() { return 6; }
struct Pt { int x, y; };
struct S { int v; S(int a) : v(a + f()) {} };
struct D { int v; D(int a) : v(a) {} ~D() { printf("~D %d\n", v); } };
extern const int dyn = f();
extern const Pt dp = {f(), 2};
extern const int arr[2] = {1, f()};
extern const double d = f() * 1.5;
extern const S es(3);
extern const S es2 = S(4);
extern const D ed(5);
namespace n { extern const int nd = f() + 1; extern const Pt np = {1, f()}; }
extern const int *const pp = &dyn;
int main() { printf("%d %d %d %d %g %d %d %d %d %d %d\n", dyn, dp.x, dp.y, arr[1], d, es.v, es2.v, ed.v, n::nd, n::np.y, *pp); }
