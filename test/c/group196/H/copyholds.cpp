// the valid program: a copy constructor of the program's that copies a pointer member, the pointee a global's or a local's that outlives both
#include <cstdio>
struct Holder { int *p; int n; Holder(int *q) : p(q), n(0) {} Holder(const Holder &o) : p(o.p), n(o.n + 1) {} };
struct Body { int *p; int n; Body(int *q) : p(q), n(0) {} Body(const Body &o) { p = o.p; n = 7; } Body &operator=(const Body &o) { p = o.p; n = 9; return *this; } };
int main() { int x = 42; Holder h(&x); Holder c = h; std::printf("%d %d\n", *c.p, c.n); Body a(&x), b(a); a = b; std::printf("%d %d %d\n", *b.p, b.n, a.n); return 0; }
