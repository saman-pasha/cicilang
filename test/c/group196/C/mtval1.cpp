extern "C" int printf(const char *, ...);
template <class T> int sz(int) { return -1; }
struct B { template <class T> static int sz(int k) { return sizeof(T) * k; } template <int N> static int add(int x) { return x + N; } int b = 5; template <class T> int up(T t) const { return b + int(t) + int(sizeof(T)); } template <int N> auto by(int x) { return x * N * 1.5; } };
struct V : B { using F = int (*)(int); int k = 2; F pick(bool b) { return b ? sz<int> : add<5>; } template <class T> int mine(int k) { return k + sizeof(T); } template <class T> T get(int d) { return T(k + d); } template <class T, class U> int two(T, U) { return sizeof(T) + 10 * sizeof(U); }
  int go() { int (V::*m)(int) = &V::mine<char>; int (V::*q)(int) = &V::template mine<long>; auto l = [] { return sz<short>(1) + add<1>(2); }; F f = &add<7>; return (this->*m)(1) + (this->*q)(1) + l() + f(1); } struct In { int k() { F f = sz<char>; return f(3); } }; };
int call(int (*f)(int), int x) { return f(x); }
struct W { template <class T> static int one(int x) { return x * int(sizeof(T)); } int all() { return call(one<int>, 2) + call(&one<char>, 3) + call(one<short>, 4); } static constexpr int (*tab[])(int) = { one<int>, one<char> }; };
template <class... Ts> struct D { template <class T> static int one(int k) { return sizeof(T) * k; } int at(int i) const { static int (*const t[])(int) = { one<Ts>... }; return t[i](2); } ~D() { int (*const t[])(int) = { &one<Ts>..., one<char> }; printf("%d\n", t[sizeof...(Ts)](7)); } };
template <class C, class R, class... A> R run(C &c, R (C::*f)(A...), A... a) { return (c.*f)(a...); }
int main() { V v; printf("%d %d %d\n", v.pick(true)(2), v.pick(false)(2), v.go()); V::In i; W w; printf("%d %d %d\n", i.k(), w.all(), W::tab[0](5) + W::tab[1](6)); int (*g)(int) = sz<int>; printf("%d\n", g(1)); D<int, char, double> d; printf("%d %d %d\n", d.at(0), d.at(1), d.at(2));
  long (V::*h)(int) = &V::get<long>; auto t = &V::two<int, char>; printf("%ld %d %d %g %ld\n", (v.*h)(3), (v.*t)(1, 'c'), (v.*&V::up<short>)(4), (v.*&V::by<3>)(2), run(v, &V::get<long>, 7)); }
