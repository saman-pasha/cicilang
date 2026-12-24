extern "C" int printf(const char *, ...);
int f(int a) { return a + 1; } double f(double a) { return a + 0.5; } template <class T> T g(T x) { return x; }
struct S { int f; static int g; int h() { int a = f; int b = g; int (*p)(int) = ::f; int (*q)(int) = ::g; auto l = [this] { int c = f; return c + g; }; return a + b + p(1) + q(2) + l(); } int f2(int) { return 0; } }; int S::g = 5;
template <class T, int g> struct Tm { T f; int h(int n) { T g2 = f; { int f = n; g2 += f; } T g3 = this->f; return g2 + g + g3; } }; struct D : S { int k() { int x = f; return x + g; } };
template <class T, int g> int tv() { int x = g; return x; }
int main() { Tm<int, 3> t{4}; S s{7}; D d; d.f = 2; printf("%d %d %d %d\n", t.h(5), s.h(), d.k(), tv<int, 9>()); int f = 3; int k = f; int (*g)(int) = ::g; int m = g(k); printf("%d\n", m); }
