// 1.6.214: an alias and a typedef as a template's argument name the type, of a class, a struct, an enumeration, an instance and a pointer
extern "C" int printf(const char *, ...);
template <class Q> struct M { Q a{}; static int n; M() { ++n; } }; template <class Q> int M<Q>::n = 0; template <class Q> Q z() { return Q{}; }
struct Cx { double r = 1; int f() const { return 7; } }; struct Pl { int v; }; enum class E { a, b }; enum F { c, d }; namespace n { struct In { int k = 3; }; using Al = In; }
template <class A, class B> constexpr bool same = false; template <class A> constexpr bool same<A, A> = true;
using T = Cx; typedef T TT; using V = M<int>; using PP = Pl *; typedef const Cx KC;
M<Cx> give() { using X = Cx; M<X> r; return r; } auto mul(const Cx &x) { using R = decltype(z<Cx>()); M<R> r; return r; }
int main() {
  M<T> a; M<Cx> b = a; M<TT> c = b; M<V> d; M<M<int>> e = d; M<PP> p; M<Pl *> q = p; M<KC> k; M<const Cx> l = k; M<n::Al> m; M<n::In> o = m;
  using U = Pl; M<U> u; M<Pl> v = u; using W = E; M<W> w; M<E> x = w; typedef F Y; M<Y> y; M<F> t = y; using I = int; M<I> i; M<int> j = i; M<const U *> cu; M<const Pl *> cp = cu;
  printf("%d %d %d %d %d %d %d\n", M<Cx>::n, M<T>::n, M<M<int>>::n, M<Pl *>::n, M<Pl>::n, M<E>::n, M<n::In>::n);
  printf("%d %d %d %d\n", &z<T> == &z<Cx>, same<M<T>, M<Cx>>, same<M<W>, M<E>>, same<M<T *>, M<Cx *>>); printf("%d %d %d\n", give().a.f(), mul(b.a).a.f(), (int)same<decltype(mul(b.a)), M<Cx>>); (void)c, (void)e, (void)q, (void)l, (void)o, (void)v, (void)x, (void)t, (void)j, (void)cp; }
