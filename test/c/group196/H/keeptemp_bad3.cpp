// the address of such a temporary, by the reference
#include <cstdio>
struct S { int v; };
static S one(int n) { return S{n}; }
int main() { const S *e; { const S &r = one(3); e = &r; std::printf("%d ", e->v); } std::printf("%d\n", e->v); return 0; }
