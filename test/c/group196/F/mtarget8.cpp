// ... as arguments (1.6.214)
extern "C" int printf(const char *, ...);
struct S { static int s(int) { return 1; } static int s(long) { return 2; } int m(int) { return 3; } int m(long) { return 4; } int k = 5; template <class T> static T t(T x) { return x; } };
int f(int (*p)(int)) { return p(0); } int f(long (*p)(long)) { return 9; } int g(int (S::*p)(long)) { S s; return (s.*p)(1); } int g(int S::*) { return 7; } struct W { int (*q)(long); W(int (*p)(long)) : q(p) {} }; int w(W x) { return x.q(1) + 20; }
int main() { printf("%d %d %d %d %d %d\n", f(S::s), f(&S::s), g(&S::m), g(&S::k), w(W(S::s)), f(S::t<int>)); }
