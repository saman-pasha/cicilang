// a copy constructor of the program's whose member stores carry nothing: the copy leaves with a dead local's address
#include <cstdio>
struct Holder { int *p; int n; Holder(int *q) : p(q), n(0) {} Holder(const Holder &o) : p(o.p), n(o.n + 1) {} };
static Holder make() { int x = 42; Holder h(&x); Holder c = h; return c; }
static int clobber() { volatile int a[16]; for (int i = 0; i < 16; i++) a[i] = 7; return a[3]; }
int main() { Holder h = make(); int c = clobber(); std::printf("%d %d\n", *h.p == 42, c); return 0; }
