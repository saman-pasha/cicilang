// ... a reference to it returned
#include <cstdio>
#include <cstdlib>
struct S { int v; const char *n; const char *name() const { return n; } const S &me() const { return *this; } int get() const { return v; } };
static S one(int n) { return S{n, "one"}; } static const char *name() { return "nm"; } static int num() { return 4; } static int *nw() { return (int *)std::malloc(4); }
const S &h12() { const S &q = one(7); return q; }
int main() { return 0; }
