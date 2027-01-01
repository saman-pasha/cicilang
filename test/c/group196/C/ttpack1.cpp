extern "C" int printf(const char *, ...);
template <class D> struct A { int a = 1; A() { printf("A "); } }; template <class D> struct B { int b = 2; B() { printf("B "); } };
template <class D, template <class> class... Ms> struct Mix : Ms<D>... { int n() const { return sizeof...(Ms); } int m = (0 + ... + sizeof(Ms<D>)); }; struct V : Mix<V, A, B> { };
template <template <class> class... Ms> struct Names { static constexpr int n = sizeof...(Ms); template <class T> struct on : Ms<T>... { }; };
template <class T, template <class> class... Ms> void make() { int k = 0; ((Ms<T>{}, ++k), ...); printf("%d\n", k); }
template <template <class> class M, template <class> class... R> struct First { template <class T> using t = M<T>; static constexpr int rest = sizeof...(R); };
template <class T, template <class> class... Ms> struct Fwd { using on = typename Names<Ms...>::template on<T>; using f = typename First<Ms...>::template t<T>; };
int main() { V v; printf("%d %d %d %d\n", v.a, v.b, v.n(), v.m); make<int, A, B, A>(); make<int>(); Fwd<char, B, A>::on o; printf("%d %d %d\n", o.a, o.b, Names<A, B>::n); Fwd<char, B, A>::f f; printf("%d %d %zu\n", f.b, First<A, B, B>::rest, sizeof(o)); }
