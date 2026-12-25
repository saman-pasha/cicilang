// of two templates the more specialized: a parameter of a type of its own beside a deduced one
extern "C" int printf(const char *, ...);
template <class T> struct V { T t; }; struct S { int a; }; typedef int I; typedef const char *cp; enum E { e1 };
template <class T, class U> int a(T, U) { return 1; } template <class T> int a(T, int) { return 2; } template <class T> int a(T, S) { return 3; } template <class T> int a(T, const char *) { return 4; } template <class T> int a(T, V<int>) { return 5; } template <class T> int a(T, V<T>) { return 6; }
template <class U> int b(int, U) { return 1; } template <class T> int b(T, T) { return 2; } template <class T> int b(I, T *) { return 3; }
template <class T, class U> int c(const T &, const U &) { return 1; } template <class T> int c(const T &, const S &) { return 2; } template <class T> int c(const T &, int &&) { return 3; }
template <class T, class... R> int d(T, R...) { return 1; } template <class T> int d(T, long) { return 2; } template <class T> int d(T, long, int) { return 3; } template <class... R> int d(E, R...) { return 4; }
struct M { template <class T, class U> int m(T, U) { return 1; } template <class U> int m(char, U) { return 2; } template <class T, class U> M(T, U) : k(1) {} template <class T> M(T, S) : k(2) {} int k; };
template <class T> int f(T, T) { return 1; } template <class T> int f(T, double) { return 2; } template <class R, class T> R g(T, int) { return 1; } template <class R, class T, class U> R g(T, U) { return 2; }
template <class T> int n(T, S) { return 1; } template <class T> int n(T *, const S &) { return 2; } template <class T> int n(T **, const int) { return 3; } template <class T> int n(T, int) { return 4; }
int main() { S s{1}; int j = 2, *jp = &j; printf("%d %d %d\n", n(&j, s), n(&jp, 1), n(j, 1)); V<int> v; V<char> w; int i = 1; printf("%d %d %d %d %d %d %d\n", a('a', 1), a('a', 1L), a(1, s), a(1, "x"), a('a', v), a('c', w), a(1L, i));
  printf("%d %d %d\n", b(1, 2L), b('a', 'b'), b(1, &i)); printf("%d %d %d\n", c(1, 2L), c(1, s), c(1, 2)); printf("%d %d %d %d %d\n", d(1), d(1, 2L), d(1, 2L, 3), d(1, 2L, 3, 4), d(e1, 1));
  M m('a', s); M m2(1, 2); printf("%d %d %d %d\n", m.m(1, 2), m.m('a', 2), m.k, m2.k); printf("%d %d %d %d\n", f(1, 2.0), f(1, 1), g<int>('a', 1), g<long, char>('a', 1) == 1L); return 0; }
