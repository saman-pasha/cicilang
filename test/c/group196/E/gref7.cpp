// a static local's, a static member's and a namespace's
extern "C" int printf(const char *, ...);
int v = 3; int &hr() { return v; } struct S { int a; ~S() { printf("d%d ", a); } }; S mk(int k) { return S{k}; }
int f() { static int &w = hr(); w++; static const S &s = mk(4); return w + s.a; }
struct M { static int &m; }; int &M::m = hr(); namespace n { int &z = hr(); }
int main() { f(); printf("%d ", f()); M::m = 20; n::z++; printf("%d | ", v); }
