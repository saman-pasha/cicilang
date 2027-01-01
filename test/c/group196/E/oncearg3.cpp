extern "C" int printf(const char *, ...);
struct S { static constexpr int c = 7; int v; enum { e1 = 5 }; static int (*fp)(int); struct N { int q; }; }; int neg(int x) { return -x; } int (*S::fp)(int) = neg;
int calls; S so{5}; S &gs() { ++calls; return so; } S *ps() { ++calls; return &so; } S mk() { ++calls; return S{6}; }
#define P(e) calls = 0; t = (e); printf("%d:%d ", t, calls);
int main() { int t = 0; P(gs().e1) P(ps()->e1) P(gs().fp(3)) P(ps()->fp(4)) P(mk().c) P(gs().c) P(ps()->c) int a[2] = {gs().c, mk().c}; printf("%d %d\n", a[0], calls); return 0; }
