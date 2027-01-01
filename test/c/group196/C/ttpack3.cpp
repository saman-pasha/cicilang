template <class T> struct Vec { }; struct P { }; typedef int I; template <class T> using Al = Vec<T>;
template <template <class> class M> struct S { };
template <class T, template <class> class... M> struct L { };
S<Vec> a; S<Al> b; S<P> c;
L<int, Vec, Al> d; L<int, Vec, P> e; S<int> f; S<I> g;
S<3> h; int main() { L<int, Vec, int> k; }
