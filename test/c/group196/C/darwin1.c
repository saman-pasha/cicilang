// 1.6.214: GCC's aliases on a Darwin target, each an error
int f(void) { return 1; }
int g(void) __attribute__((alias("f")));
int h(void) __attribute__((weak, alias("f")));
extern int v1; int v = 2;
extern int v1 __attribute__((alias("v")));
static int w(void) __attribute__((weakref("f")));
int i1(void) __attribute__((ifunc("res")));
int k(void) __attribute__((alias("nope")));
int (*p)(void) __attribute__((alias("f")));
void *res(void) { return f; }
int main(void) { return g() + w(); }
#pragma weak zz = f
extern int zz(void); int q(void) { return zz(); }
