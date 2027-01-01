#include <cstdio>
struct S { int m; int k; double d; int g() { return k; } int h() const { return m; } virtual int v() { return 5; } };
template<int (S::*F)()> int cf(S &s) { return (s.*F)(); } template<int (S::*F)() const> int cc(const S *s) { return (s->*F)(); } template<auto F> int af(S &s) { return (s.*F)(); }
int main() { S s; s.m = 7; s.k = 9; printf("%d %d %d %d\n", cf<&S::g>(s), cc<&S::h>(&s), cf<&S::v>(s), af<&S::g>(s)); }
