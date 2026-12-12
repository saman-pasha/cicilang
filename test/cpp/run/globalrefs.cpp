// A REFERENCE AT NAMESPACE SCOPE IS ITS OBJECT'S ADDRESS (1.6.131; [dcl.init.ref]/5, [basic.start.static]/2): one bound to a
// global, to a member of one, to a member's element, to an element of a two-dimensional array, to an array whole, to a
// function, in a namespace, a class's static reference member, and one declared `extern' first; and one bound to a constant,
// a temporary of static storage ([class.temporary]/6). A member's and an element's were `not lowered yet: global_init(...)',
// and a constant's `@lit = global ptr 42', which LLVM's parser refused
#include <cstdio>
struct S { int a; int b[3]; int get() const { return a + b[0]; } };
struct T { S s; S *p; };
S g = { 1, { 2, 3, 4 } };
T t = { { 5, { 6, 7, 8 } }, &g };
int arr[2][3] = { { 1, 2, 3 }, { 4, 5, 6 } };
static int &sr = g.a;
S &rs = g;
S &rts = t.s;
int &deep = t.s.b[2];
int &row = arr[1][2];
int (&whole)[3] = arr[0];
const int &lit = 42;
const double &dl = 2.5;
static int twice(int x) { return 2 * x; }
int (&rf)(int) = twice;
namespace ns { int v = 9; int &rv = v; }
struct C { static int n; static int &rn; };
int C::n = 11;
int &C::rn = C::n;
extern int &later;
int target = 13;
int &later = target;
int main() {
    sr += 10;
    rs.b[1] += 100;
    deep += 1;
    row *= 2;
    whole[1] = 20;
    ns::rv += 1;
    C::rn += 1;
    later += 1;
    std::printf("%d %d %d %d %d %d\n", g.a, g.b[1], rs.get(), rts.get(), t.s.b[2], arr[1][2]);
    std::printf("%d %d %.1f %d %d %d %d\n", arr[0][1], lit, dl, rf(21), ns::v, C::n, target);
    return 0;
}
