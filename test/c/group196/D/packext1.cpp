// an explicitly given argument of a pack, which the call's argument extends; packs of templates in a member and a pattern
extern "C" int printf(const char *, ...);
template <class... T> struct V { static const int n = sizeof...(T); }; template <class T> struct A { T t; }; template <class T> struct B { T b; int c; }; template <class T, class U> struct D { T t; U u; };
template <class T, template <class> class... Y> struct U { using type = V<Y<T>...>; static int sum() { return (sizeof(Y<T>) + ... + 0); } template <class F> static int each(F f) { return (f(Y<T>()) + ... + 0); } };
template <class T, template <class> class... Y> int both(V<Y<T>...>) { return sizeof...(Y) * 10 + sizeof(T); }
template <class T, template <class> class... Y> int calls(T t) { int a[] = { (int) sizeof(Y<T>)..., 0 }; return a[0] * 100 + a[1]; }
template <class... T> int pre(V<A<T>...>) { return (sizeof(T) + ... + 0); }
template <class T, class... R> int pre2(V<D<T, R>...>) { return sizeof(T) * 100 + (sizeof(R) + ... + 0); }
template <class... T> int bare(V<T...>) { return (sizeof(T) + ... + 0); } template <int... N> struct Sq {}; template <int... N> int sq(Sq<N...>) { return (N + ... + 0); }
template <template <class> class... Y> int given(V<Y<int>...>) { return sizeof...(Y); }
struct S { template <int N> int m() { return N; } template <class T> int m() { return sizeof(T) * 100; } template <template <class> class Q> int m() { return sizeof(Q<char>) + 7000; } template <template <class> class... Q> int all() { return (sizeof(Q<char>) + ... + 0); } };
template <class T> struct O { template <class X> struct In { X x; T t; }; }; template <class T> struct In { char c[33]; };
int main() {
  printf("%d %d\n", U<int, A, B>::type::n, U<int, A, B>::sum()); printf("%d\n", U<char, A, B>::each([](auto x) { return (int) sizeof x; }));
  printf("%d %d\n", both(V<A<int>, B<int>>()), calls<char, A, B>('a')); printf("%d %d %d\n", pre<int>(V<A<int>, A<char>>()), pre<int, char>(V<A<int>, A<char>>()), pre2<int, char>(V<D<int, char>, D<int, long>>()));
  printf("%d %d %d\n", bare<int>(V<int, char>()), bare<int, char>(V<int, char>()), sq<4>(Sq<4, 5>()));
  printf("%d %d\n", given<A>(V<A<int>, B<int>>()), given<A, B>(V<A<int>, B<int>>())); S s; printf("%d %d %d %d\n", s.m<3>(), s.m<long>(), s.m<A>(), s.all<A, B, O<int>::In>()); return 0; }
