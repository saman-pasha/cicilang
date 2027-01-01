extern "C" int printf(const char *, ...);
namespace app { template <class A> struct Tq { template <class T, int N> struct In { int n; In(); In(T); ~In(); int h() const; static int s; T at(A a, T t); template <class U> int m(U); }; In<A, 2> mk() { return In<A, 2>(); } }; struct Pl { template <class T> class Q { int q; public: Q(int); int get(); static int c; }; };
template <class A> template <class T, int N> Tq<A>::In<T, N>::In() : n(N) {}
template <class A> template <class T, int N> Tq<A>::In<T, N>::In(T t) : n(N + (int)t) {}
template <class A> template <class T, int N> int Tq<A>::In<T, N>::h() const { return n * (int)sizeof(A); }
}
template <class A> template <class T, int N> app::Tq<A>::In<T, N>::~In() { printf("~In%d ", N); }
template <class A> template <class T, int N> int app::Tq<A>::In<T, N>::s = N + sizeof(A);
template <class A> template <class T, int N> T app::Tq<A>::In<T, N>::at(A a, T t) { return a + t; }
template <class T> app::Pl::Q<T>::Q(int k) : q(k) {}
template <class T> int app::Pl::Q<T>::get() { return q + sizeof(T); }
template <class T> int app::Pl::Q<T>::c = sizeof(T);
int main() { app::Tq<char>::In<long, 3> a; app::Tq<int>::In<int, 4> b(5); auto c = app::Tq<short>().mk(); printf("%d %d %d %d %d %ld\n", a.h(), b.h(), c.h(), a.s, b.s, a.at('a', 3)); app::Pl::Q<int> q(1); app::Pl::Q<char> r(2); printf("%d %d %d %d\n", q.get(), r.get(), q.c, app::Pl::Q<char>::c); }
