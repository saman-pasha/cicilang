// a member function's address in a temporary that a reference keeps, read after the reference's block
#include <cstdio>
struct S { int v; const S *begin() const { return this; } const S *end() const { return this + 1; } };
static S one(int n) { return S{n}; }
int main() { const S *e; { const S &r = one(3); e = r.end(); std::printf("%d ", e[-1].v); } std::printf("%d\n", e[-1].v); return 0; }
