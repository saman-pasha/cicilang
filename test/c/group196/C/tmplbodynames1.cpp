// the names that a template's body declares, in a template-id (1.6.214): an alias of the body's and a constant of it were undeclared
extern "C" int printf(const char *, ...);
template <class U, int N = 2> struct Mat { U a[N]; int n() const { return N; } }; struct X { int v; }; template <class...> struct Ts { static constexpr int k = 5; };
template <class A> int f(const A &a) { using T = decltype(a * 1); Mat<T> r; r.a[1] = 5; T s{}; Mat<Mat<T>> m; m.a[1].a[0] = 1; return r.a[1] + s + m.a[1].a[0]; }
template <class A> int g(A a) { constexpr int k = 3; const int h = 4; enum { e = 5, e2 }; enum class C { p }; struct L { int z; }; Mat<int, k> m; Mat<L, h> q; Mat<A, e> w; Mat<C, e2> c; q.a[0].z = a; return m.n() + q.n() + w.n() + c.n() + q.a[0].z; }
template <class A> int h(A a) { auto l = [](auto x) { using R = decltype(x); Mat<R> r{{x, x}}; return r.a[1]; }; auto t = []<class Q>(Q q) { Mat<Q, 3> z{{q}}; return z.n() + z.a[0]; }; return l(a) + t(a); }
template <class A> struct K { template <class B> int m(B b) { typedef B D; Mat<D> r{{b, b}}; Mat<A> s{}; return r.a[0] + s.a[0]; } int o() { using Z = Ts<A, K>; Ts<Z> z; return z.k; } };
template <class A> int i(A a) { if (using T = A; true) { Mat<T> r{{a}}; return r.a[0]; } return 0; }
template <class... A> int j(A... as) { using F = Ts<A...>; Ts<F, Mat<F>> t; int n = 0, arr[] = {as...}; for (int v : arr) { using V = decltype(v); Mat<V, sizeof...(A)> m{}; n += v + m.n(); } return n + t.k; }
int main() { printf("%d %d %d %d %d %d %d\n", f(2), g(1), h(4), K<int>().m(7), K<X>().o(), i(9), j(1, 2, 3)); }
