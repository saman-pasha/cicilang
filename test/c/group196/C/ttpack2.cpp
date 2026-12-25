extern "C" int printf(const char *, ...);
template <class T> struct Vec { T v[2]{}; }; template <class T> struct One { T v{}; }; template <class T, int N = 3> struct Arr { T v[N]{}; };
template <class T, template <class> class... Ms> int total(const Ms<T> &...m) { return (int(sizeof(m)) + ... + 0) * 100 + sizeof(T); }
template <class T, template <class> class... Ms> int byval(T t, Ms<T>... m) { return (int(m.v[0]) + ... + t); }
template <template <class> class... Ms, class T> int each(T t) { return (sizeof(Ms<T>) + ...); }
template <class X> struct Is { static constexpr int v = 0; }; template <template <class> class... Ms> struct List { }; template <template <class> class... Ms> struct Is<List<Ms...>> { static constexpr int v = 1 + sizeof...(Ms); };
template <template <class, class...> class C, class T> struct Bind { using type = C<T>; }; template <class T, class... U> struct Two { int n = 1 + sizeof...(U); };
int main() { Vec<int> a; One<int> b; Vec<short> c; c.v[0] = 4; printf("%d %d %d\n", total(a, b), total(c), byval(short(3), c, c)); printf("%d %d %d\n", each<Vec, Arr>('c'), Is<List<Vec, Vec>>::v, Is<int>::v); Bind<Two, int>::type t; printf("%d\n", t.n); }
