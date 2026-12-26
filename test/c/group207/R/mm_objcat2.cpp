extern "C" int printf(const char *, ...);
struct S { int v; S(int x) : v(x) {} ~S() {} int q() & { return 1; } int q() const & { return 2; } int q() && { return 3; } int q() const && { return 4; } }; S mk(int x) { return S(x); } const S cmk(int x) { return S(x); }
struct U { int v; U(int x) : v(x) {} int q() & { return 1; } int q() const & { return 2; } int q() && { return 3; } int q() const && { return 4; } }; U um(int x) { return U(x); }
struct V { int v; V(int x) : v(x) {} ~V() {} int q() & { return 1; } int q() && { return 3; } }; V vm(int x) { return V(x); }
int main() { printf("%d%d%d %d%d %d%d\n", mk(1).q(), cmk(1).q(), S(1).q(), um(1).q(), U(1).q(), vm(1).q(), V(1).q()); }
