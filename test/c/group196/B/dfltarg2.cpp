/* a member's default argument of its own parameter's type (1.6.196) */
extern "C" int printf(const char *, ...);
struct S { int x; };
struct C { int m(S a, int b = {}) { return b + a.x; } int n(double a, unsigned char b = {}) { return b; } static int s(S a, long b = {}) { return b; } C(S a, int q = {}) : v(q) {} int v; };
int main() { C c(S{9}); printf("%d %d %d %d\n", c.m(S{1}), c.n(2.5), C::s(S{1}), c.v); }
