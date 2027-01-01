template <class T> int k(const T &, const T &) { return 1; } template <class T, class U> int k(const T &, U) { return 2; }
template <class T> int m(T, const T &) { return 1; } template <class T, class U> int m(T, U) { return 2; }
template <class T> int n(T &, T) { return 1; } template <class T, class U> int n(T &, U &&) { return 2; }
template <class T> int o(T *, T) { return 1; } template <class T, class U> int o(T, U) { return 2; }
extern "C" int printf(const char *, ...);
int main() { int x = 1; const int y = 2; printf("%d %d %d %d %d\n", k(1, 2), k(1, 2.0), m(1, 2), m(x, 'c'), o(&x, 1)); return 0; }
