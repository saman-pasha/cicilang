// STATIC CONSTEXPR MEMBERS OF A CLASS TYPE, MADE BY THEIR DEFAULT CONSTRUCTOR (1.6.219)
#include <cstdio>
struct S { constexpr S() : v(1) {} int v; }; struct A { int v = 4; };
struct V { static constexpr S s; static constexpr S t{}; static constexpr A a{}; int k; };
template <class X> struct W { static constexpr X z{}; static constexpr S q; X k; };
int main() { W<int> w; w.k = 2; std::printf("%d %d %d %d\n", V::s.v, V::t.v, V::a.v, w.k + W<int>::z + W<int>::q.v); return 0; }
