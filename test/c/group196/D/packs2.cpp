// packs in their expansions, each a program
#include <initializer_list>
extern "C" int printf(const char *, ...);
template <class... T> struct L { static const int n = sizeof...(T); }; int g(int a = 0, int b = 0, int c = 0) { return a * 100 + b * 10 + c; }
template <class... T, int... N> int f(L<T...>, T... t) { int a[] = { N..., (int) t... }; int k = (t + ...); auto h = [t...] { return g(t...); }; auto h2 = [&](T... u) { return g(u...); }; int s = 0; ((s += g(t)), ...); ([&] { s += t; }(), ...); for (int x : { (int) t... }) s += x; return a[0] + k + h() + h2(t...) + s + sizeof...(t) + L<L<T>...>::n + g(t...) + (int) (sizeof(T) + ...); }
template <class... B> struct D : B... { using B::operator()...; D(B... b) : B(b)... {} }; template <class... B> D(B...) -> D<B...>;
template <class... T> struct S { int v[sizeof...(T)] = { (int) sizeof(T)... }; template <class... U> int m(U... u) { return (0 + ... + u) + sizeof...(T); } }; template <class T, class... R> int q(T t, R... r) { if constexpr (sizeof...(r) == 0) return t; else return t * 2 + q(r...); }
template <int... N> int sum() { int s = 0; int t[] = { N... }; for (int n : t) s += n; return s; } template <class... T> int nm(T... t) { auto l = [](auto w) { return w + 1; }; { int t3 = 3; return l(t3); } } template <class... T> int rd(T... t) { int s = sizeof...(t); { int t = 5; s += t; } return s; } template <class... A> bool all(A... a) { return (... && a); }
int main() { printf("%d\n", f(L<int, char>(), 1, (char) 2)); D d{ [](int x) { return x + 1; }, [](const char *s) { return s[0]; } }; printf("%d %d\n", d(1), d("a")); S<int, char, double> s; printf("%d %d %d %d\n", s.v[0], s.v[1], s.v[2], s.m(1, 2, 3)); printf("%d %d %d %d %d %d\n", rd(1, 2), q(1, 2, 3), sum<1, 2, 3>(), nm(1), all(true, false), all()); return 0; }
