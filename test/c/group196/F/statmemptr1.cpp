// static pointers to functions and to members initialized in their class (1.6.214)
extern "C" int printf(const char *, ...);
int inc(int k) { return k + 1; } struct A { int v; int f() { return v; } };
struct S { static inline int (*pf)(int) = inc; static inline int A::*pm = &A::v; static inline int (A::*pg)() = &A::f; static inline int (*pa[2])(int) = {inc, inc}; static int (*pd)(int); static inline int (&rf)(int) = inc; }; int (*S::pd)(int) = inc;
int main() { A a{5}; printf("%d %d %d %d %d %d %d\n", S::pf(1), a.*S::pm, (a.*S::pg)(), S::pa[1](7), S::pd(8), S::rf(9), (int) sizeof(S)); }
