// A LOCAL RETURNED BY ITS NAME FOR A REFERENCE RESULT AT C++23 (1.6.133; [expr.prim.id.unqual]/3, P2266): an rvalue reference
// parameter and a local object are xvalues there, and bind an rvalue reference result; a static local, a reference
// parameter and a member are lvalues still
#include <cstdio>
static int g = 5;
static int &&pass(int &&x) { return x; }
static int &stat() { static int s = 7; return s; }
static int &same(int &x) { return x; }
static const int &cst(int x) { static int keep; keep = x; return keep; }
struct B { int n = 3; int &get() { return n; } };
int main() {
    B b;
    int a = pass(4) + stat() + same(g) + cst(9) + b.get();
    stat() += 1; same(g) += 1; b.get() += 1;
    std::printf("%d %d %d %d\n", a, stat(), g, b.n);
    return 0;
}
