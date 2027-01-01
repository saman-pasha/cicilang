#include <cstdio>
struct E { E() {} ~E() {} int k = 1; const char *p = "x"; int *q = nullptr; };
int main() { E e, e2; e2.p = "y"; int z = 4; e2.q = &z; e = e2; std::printf("%s %d\n", e.p, *e.q); return 0; }
