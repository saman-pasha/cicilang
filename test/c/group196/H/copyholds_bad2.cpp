// the same through a copy constructor whose body copies, and a copy assignment operator
#include <cstdio>
struct Holder { int *p; int n; Holder() : p(nullptr), n(0) {} Holder(const Holder &o) { p = o.p; n = 1; } Holder &operator=(const Holder &o) { p = o.p; n = 2; return *this; } };
static Holder make() { int x = 42; Holder h; h.p = &x; Holder c; c = h; return c; }
static int clobber() { volatile int a[16]; for (int i = 0; i < 16; i++) a[i] = 7; return a[3]; }
int main() { Holder h = make(); int c = clobber(); std::printf("%d %d\n", *h.p == 42, c); return 0; }
