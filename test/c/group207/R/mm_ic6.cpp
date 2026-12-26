extern "C" int printf(const char *, ...);
struct S { int v; S(int x) : v(x) {} S(const S &o) : v(o.v) { printf("c%d ", v); } S(S &&o) : v(o.v) { printf("m%d ", v); o.v = -1; } ~S() { printf("~%d ", v); } }; struct D : S { int w = 8; using S::S; };
S mk(int x) { return S(x); } D md(int x) { return D(x); } S gq(1); int k(const S &) { return 1; } int k(S &) { return 2; } int k(S &&) { return 3; }
auto &&g3 = static_cast<const S &>(gq); auto &&g5 = static_cast<const S &>(md(5)); auto &&g6 = static_cast<const S &>(mk(5));
int main() { auto &&l5 = static_cast<const S &>(md(5)); auto &&l6 = static_cast<const S &>(mk(6)); printf("%d%d%d %d%d\n", k(g3), k(g5), k(g6), k(l5), k(l6)); }
