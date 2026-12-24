extern "C" int printf(const char *, ...);
template <class T> int s(T &&) { return 1; } template <class T> int s(const T &) { return 2; }
template <class T> int a(T &&) { return 1; } template <class T> int a(T &) { return 2; }
template <class T> int b(T *) { return 1; } template <class T> int b(T) { return 2; } template <class T> int b(const T *) { return 3; }
template <class T> int c(T, T) { return 1; } template <class T, class U> int c(T, U) { return 2; }
template <class T> int d(T (&)[3]) { return 1; } template <class T> int d(T *) { return 2; } template <class T> int d(const T &) { return 3; }
template <class T> struct V { T v; }; template <class T> int e(T) { return 1; } template <class T> int e(V<T>) { return 2; } template <class T> int e(const V<T> &) { return 3; }
template <class T> int g(T, ...) { return 1; } template <class T> int g(T) { return 2; } template <class... T> int h(T...) { return 1; } template <class T> int h(T) { return 2; }
template <class T> int k(T, int = 0) { return 1; } template <class T> int k(T *) { return 2; } template <class R, class A> int m(R (*)(A)) { return 1; } template <class T> int m(T) { return 2; } int fn(char) { return 0; }
int main() { int x = 0; const int y = 0; const int *p = &y; int *q = &x; int arr[3]; printf("%d %d %d\n", s(x), s(y), s(1)); printf("%d %d %d\n", a(x), a(y), a(1)); printf("%d %d %d\n", b(p), b(q), b(x)); printf("%d %d\n", c(1, 2), c(1, 'a')); printf("%d %d %d\n", d(q), d(x), d(p)); V<int> v{}; printf("%d\n", e(x)); printf("%d %d\n", h(1), h(1, 2)); printf("%d %d\n", m(fn), m(&x)); printf("%d\n", k(1)); }
