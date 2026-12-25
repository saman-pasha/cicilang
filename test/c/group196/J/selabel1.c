#include <stdio.h>
int f(int n) { int a[n]; a[0] = 4; void *p = n > 2 ? &&L : &&M; goto *p; L: return a[0]; M: return a[0] + 1; }
int g(int n) { void *p = &&L; int s = 0; L: ; int a[n]; a[n - 1] = n; s += a[n - 1]; if (--n > 0) goto *p; return s; }
int h(int n) { int k = ({ if (n > 3) goto out; n = 30; out: more: n + 1; }); return k; }
int main(void) { printf("%d %d %d %d %d\n", f(3), f(1), g(5), h(2), h(9)); return 0; }
