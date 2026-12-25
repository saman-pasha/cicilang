template <template <class> class F, class T = int> struct Q { F<T> f; };
template <class T> struct B { Q<B> *q; };
struct S { };
typedef int I;
Q<B> a;
Q<int> b;
Q<3> c;
Q<B, 4> d;
Q<S> e;
Q<I> f;
template <template <class> class F> constexpr int m() { return 1; }
template <class T> using A = T *;
int g = m<B>() + m<A>();
int h = m<int>();
int i = m<3>();
int j = m<S>();
