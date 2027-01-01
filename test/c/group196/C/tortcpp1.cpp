extern "C" int printf(const char *, ...);
template <class T, T V> struct integral { static constexpr T value = V; using type = integral; constexpr operator T() const { return V; } };
using true_t = integral<bool, true>; using false_t = integral<bool, false>;
template <class A, class B> struct same : false_t {}; template <class A> struct same<A, A> : true_t {};
template <class T> struct unref { using type = T; }; template <class T> struct unref<T &> { using type = T; }; template <class T> struct unref<T &&> { using type = T; };
template <class T> using unref_t = typename unref<T>::type;
template <bool B, class T = void> struct enable {}; template <class T> struct enable<true, T> { using type = T; };
template <class T> constexpr T &&fwd(unref_t<T> &t) { return static_cast<T &&>(t); }
template <class T> constexpr unref_t<T> &&mv(T &&t) { return static_cast<unref_t<T> &&>(t); }
template <class... Ts> struct tuple; template <> struct tuple<> {};
template <class H, class... Ts> struct tuple<H, Ts...> : tuple<Ts...> { H h; tuple(H x, Ts... xs) : tuple<Ts...>(xs...), h(x) {} };
template <int I, class H, class... Ts> auto &get(tuple<H, Ts...> &t) { if constexpr (I == 0) return t.h; else return get<I - 1>(static_cast<tuple<Ts...> &>(t)); }
template <class... Ts> constexpr int sum(Ts... xs) { return (xs + ... + 0); }
template <class... Ts> constexpr bool all(Ts... xs) { return (... && xs); }
template <class T, class = void> struct has_size : false_t {}; template <class... > using void_t = void; template <class T> T &&declv();
template <class T> struct has_size<T, void_t<decltype(declv<T>().size())>> : true_t {};
struct Sz { int size() { return 4; } }; struct NoSz {};
template <class T> typename enable<has_size<T>::value, int>::type sz(T t) { return t.size(); }
template <class T> typename enable<!has_size<T>::value, int>::type sz(T) { return -1; }
template <class D> struct Cmp { friend bool operator!=(const D &a, const D &b) { return !(a == b); } bool lt(const D &o) const { return static_cast<const D &>(*this).key() < o.key(); } };
struct Pt : Cmp<Pt> { int x; Pt(int a) : x(a) {} int key() const { return x; } friend bool operator==(const Pt &a, const Pt &b) { return a.x == b.x; } };
template <unsigned N> struct Fib { static constexpr unsigned long v = Fib<N - 1>::v + Fib<N - 2>::v; }; template <> struct Fib<0> { static constexpr unsigned long v = 0; }; template <> struct Fib<1> { static constexpr unsigned long v = 1; };
constexpr int gcd(int a, int b) { while (b) { int t = a % b; a = b; b = t; } return a; }
template <class T, int N> struct Arr { T d[N]; constexpr int size() const { return N; } T *begin() { return d; } T *end() { return d + N; } }; template <class T, class... U> Arr(T, U...) -> Arr<T, 1 + sizeof...(U)>;
template <class F, class... A> decltype(auto) call(F &&f, A &&...a) { return fwd<F>(f)(fwd<A>(a)...); }
template <template <class> class W, class T> struct Rebind { using type = W<T>; }; template <class T> struct Box { T v; };
template <class T> T mx(T a, T b) { return a < b ? b : a; } template <> const char *mx(const char *a, const char *b) { return *a < *b ? b : a; }
int refs(int &x) { return x = 9; } int refs(int &&x) { return x + 1; } template <class T> int pass(T &&t) { return refs(fwd<T>(t)); }
static_assert(same<Rebind<Box, int>::type, Box<int>>::value); static_assert(gcd(48, 36) == 12); static_assert(all(true, 1, 'c') && !all(1, 0));
int main() {
  tuple<int, char, double> t(1, 'z', 2.5); get<0>(t) += 41; printf("%d %c %g %zu\n", get<0>(t), get<1>(t), get<2>(t), sizeof(t));
  printf("%d %d %d %lu\n", sum(1, 2, 3), sz(Sz{}), sz(NoSz{}), Fib<50>::v);
  Arr a{ 3, 1, 2 }; int s = 0; for (int x : a) s = s * 10 + x; printf("%d %d\n", s, a.size());
  int i = 1; printf("%d %d %d\n", pass(i), pass(5), i); printf("%d %s\n", mx(3, 7), mx("ab", "cd")); Pt p(1), q(2); printf("%d %d\n", p != q, p.lt(q));
  printf("%d\n", call([](int a, int &b) { b = 7; return a * b; }, 6, i)); printf("%d\n", i); Pt &&r = mv(p); printf("%d\n", r.x);
}
