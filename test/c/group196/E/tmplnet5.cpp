extern "C" int printf(const char *, ...);
template <class T, class U> struct Pair { T a; U b; Pair(T x, U y) : a(x), b(y) {} template <class V> Pair(const Pair<V, V> &o) : a(o.a), b(o.b) {} }; template <class T, class U> Pair(T, U) -> Pair<T, U>;
template <class... Ts> struct Tup; template <> struct Tup<> { static constexpr int size = 0; int sum() const { return 0; } }; template <class H, class... T> struct Tup<H, T...> : Tup<T...> { H h; static constexpr int size = 1 + sizeof...(T); Tup(H x, T... r) : Tup<T...>(r...), h(x) {} int sum() const { return (int) h + Tup<T...>::sum(); } };
template <int I, class H, class... T> auto &get(Tup<H, T...> &t) { if constexpr (I == 0) return t.h; else return get<I - 1>(static_cast<Tup<T...> &>(t)); }
template <class T> struct is_ptr { static constexpr bool value = false; }; template <class T> struct is_ptr<T *> { static constexpr bool value = true; }; template <class T> constexpr bool is_ptr_v = is_ptr<T>::value;
template <bool B, class T = void> struct en_if {}; template <class T> struct en_if<true, T> { using type = T; }; template <bool B, class T = void> using en_if_t = typename en_if<B, T>::type;
template <class T, en_if_t<is_ptr_v<T>, int> = 0> int kind(T) { return 1; } template <class T, en_if_t<!is_ptr_v<T>, int> = 0> int kind(T) { return 2; }
template <class...> using void_tt = void; template <class T, class = void> struct has_f { static constexpr int v = 0; }; template <class T> struct has_f<T, void_tt<decltype(((T *) 0)->f())>> { static constexpr int v = 1; }; struct F1 { int f(); }; struct F2 {};
template <class D> struct Crtp { int run() { return static_cast<D *>(this)->impl() + 1; } static int cnt; Crtp() { ++cnt; } }; template <class D> int Crtp<D>::cnt = 0; struct X1 : Crtp<X1> { int impl() { return 10; } }; struct X2 : Crtp<X2> { int impl() { return 20; } };
template <template <class> class C, class T> struct App { C<T> c; int sz() { return sizeof(c); } }; template <class T> struct Two { T a, b; };
template <class F, class... A> auto call(F f, A &&...a) -> decltype(f(static_cast<A &&>(a)...)) { return f(static_cast<A &&>(a)...); }
template <class T> T mx(T a, T b) { return a < b ? b : a; } template <class T, class... R> T mx(T a, T b, R... r) { return mx(mx(a, b), r...); }
template <class T, int N> int len(T (&)[N]) { return N; } template <class T> int cat(T &) { return 1; } template <class T> int cat(const T &) { return 2; } template <class T> int cat(T &&) { return 3; }
template <class T> struct Lst { struct It { T *p; T &operator*() { return *p; } It &operator++() { ++p; return *this; } bool operator!=(const It &o) const { return p != o.p; } }; T d[4]; int n = 0; void add(T x) { d[n++] = x; } It begin() { return {d}; } It end() { return {d + n}; } template <class G> int fold(G g, int s) { for (auto &x : *this) s = g(s, x); return s; } };
template <auto V> struct Con { static constexpr auto value = V; }; template <class T> requires (sizeof(T) > 2) int big(T) { return 1; } template <class T> int big(T) { return 0; }
template <class T> concept Num = requires(T a) { a + a; a * 2; }; template <Num T> T dbl(T x) { return x * 2; } auto trp(Num auto x) { return x * 3; }
template <class T> struct Out { template <class U> struct In { T t; U u; template <class W> int g(W w) { return t + u + w; } }; }; template <class T> int Out<T>::* nothing = nullptr;
int main() {
  Pair p(1, 2.5); Pair<int, long> q(Pair<short, short>(3, 4)); printf("%d %g %d %ld\n", p.a, p.b, q.a, q.b);
  Tup<int, char, double> t(1, 'a', 2.5); get<1>(t) = 'b'; get<2>(t) += 1; printf("%d %d %c %g\n", t.size, t.sum(), get<1>(t), get<2>(t));
  int i = 5; const int ci = 6; printf("%d %d %d %d %d %d %d\n", kind(&i), kind(i), has_f<F1>::v, has_f<F2>::v, cat(i), cat(ci), cat(7));
  X1 x1, x11; X2 x2; printf("%d %d %d %d\n", x1.run(), x2.run(), Crtp<X1>::cnt, X2::cnt); App<Two, short> ap; printf("%d\n", ap.sz());
  printf("%d %d %g\n", call([](int a, int &b) { b++; return a + b; }, 3, i), mx(3, 9, 4, 7), mx(1.5, 0.5)); int arr[] = {1, 2, 3, 4, 5}; printf("%d %d\n", len(arr), len("abc"));
  Lst<int> l; l.add(4); l.add(5); l.add(6); int s = 0; for (int &x : l) { x *= 2; s += x; } printf("%d %d\n", s, l.fold([](int a, int b) { return a * 10 + b; }, 0));
  printf("%d %c %d %d %d %g\n", Con<42>::value, Con<'x'>::value, big(1), big('c'), dbl(21), trp(1.5)); Out<int>::In<char> oi{1, 2}; printf("%d\n", oi.g(3.7));
}
