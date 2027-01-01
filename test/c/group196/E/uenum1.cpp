// 1.6.196: using enum and a using-declaration of an enumerator, in a block, a class, a namespace, a template and a lambda
#include <cstdio>
enum class E { t = 5, u = t + 1 }; int t = 9; namespace n { enum class F { p = 8, q }; enum O { x = 3 }; } struct C { enum class G : char { g = 'g' }; static int f(G k) { using enum G; return k == g ? 1 : 2; } };
struct S { using enum E; int f() { return (int) t * 10 + (int) u; } static int g(E e) { switch (e) { case t: return 1; case u: return 2; } return 0; } int a[(int) u]; };
int g(E e) { switch (e) { using enum E; case t: return 1; case u: return 2; } return 0; }
int f1() { using E::t; { int t = 3; if (t != 3) return 0; } return (int) t; } int f2() { using n::F::p; return (int) p; } int f3(int t) { { using enum E; return (int) t + (int) u; } }
template <class T> int tf(T v) { using enum E; return v == t; }
using enum n::F; int fl = (int) q; namespace k { using enum E; int z = (int) u; }
int main() { int u = 3; { using enum E; printf("%d %d %d\n", (int)t, (int)u, (int) sizeof(t)); auto l = [] { return (int) t; }; printf("%d\n", l()); } printf("%d %d %d %d %d %d\n", t, u, f1(), g(E::u), f2(), f3(1)); { using enum n::O; printf("%d\n", x); }
  printf("%d %d %d %d %d %d\n", S().f(), (int) S::u, S::g(E::t), (int) sizeof(S), C::f(C::G::g), tf(E::t)); printf("%d %d\n", fl, k::z); for (int i = 0; i < 1; i++) { using enum E; { int t = 7; printf("%d %d\n", t, (int) u); } } }
