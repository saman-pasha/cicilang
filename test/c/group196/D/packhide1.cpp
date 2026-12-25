// a name that a scope of the body declares again hides the function's parameter pack
#include <initializer_list>
extern "C" int printf(const char *, ...);
struct Q { int t; };
template <class... T> int a(T... t) { int s = 0; ((s += t), ...); { int t = 3; s += t; } return s + (t + ...); }
template <class... T> int b(T... t) { auto l = [](auto t) { return t + 1; }; auto m = [](int t) { return t * 2; }; auto n = [](auto... t) { return (t * ... * 1); }; return (l(t) + ...) + (m(t) + ...) + n(5, 6); }
template <class... T> int c(T... t) { int s = 0; for (int t = 0; t < 3; t++) s += t; for (int t : { 1, 2, 3 }) s += t; { int u = (t + ...), t = u + 1; s += t; } return s + (t + ...); }
template <class... T> int e(T... t) { Q q{ 7 }; Q *p = &q; int s = q.t + p->t; if (int t = sizeof...(T)) s += t; if (int z = 4; int t = z) s += t; int k = 2; while (int t = k) { s += t; k--; } switch (int t = k + 5) { case 5: s += t; } return s + (t + ...); }
template <class... T> int f(T... t) { struct L { int t; int g() { return t; } int h(int t) { return t * 10; } }; L l{ 5 }; auto [v] = l; { auto [t] = l; v += t; } { enum { t = 100 }; v += t; } { static int w, t = 1000; v += t + w; } { typedef long t; v += sizeof(t); } return l.g() + l.h(2) + l.t + v + (t + ...); }
template <class... T> int h(T... t) { int s = 0; try { throw 3; } catch (int t) { s = t; } if constexpr (sizeof...(T) > 1) { int t = 50; s += t; } return s + (t + ...); }
struct W { template <class... T> int m(T... t) { int s = 0; { double t = 2.5; s += t * 2; } return s + (t + ...); } template <class... T> W(T... t) : k((t + ...)) { { int t = 9; k += t; } } int k; };
int main() { printf("%d %d %d %d\n", a(1, 2), b(1, 2), c(1, 2), e(1, 2)); printf("%d %d %d %d\n", f(1, 2), h(1, 2), W(1, 2).k, W(3).m(1, 2)); return 0; }
