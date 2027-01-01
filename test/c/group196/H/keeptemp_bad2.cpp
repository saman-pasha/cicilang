// ... of the temporary that a range keeps
#include <cstdio>
struct S { int v; const S *begin() const { return this; } const S *end() const { return this + 1; } };
static S one(int n) { return S{n}; }
int main() { const S *e = nullptr; for (const S &x : one(3)) e = &x; std::printf("%d\n", e->v); return 0; }
