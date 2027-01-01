extern "C" int printf(const char *, ...);
template <class T, int N> int z(const T (&)[N]) { return 1; } template <class T> int z(const T &) { return 2; }
template <class T, int N> int y(T (&)[N]) { return 1; } template <class T> int y(const T *) { return 2; }
template <class T, int N> int x(T (&)[N]) { return 1; } template <class T> int x(T) { return 2; }
template <class T, int N> int w(T (&)[N]) { return 1; } template <class T> int w(T *, int = 0) { return 2; }
struct S { int f(int) const { return 1; } int f(long) { return 2; } int g(int, int) { return 1; } int g(long, int) const { return 2; } int h(int) const { return 1; } int h(double) { return 2; } int i(const char *) const { return 1; } int i(int) { return 2; } };
int main() { int ar[3]; const int ca[2] = {}; S s; const S cs{}; printf("%d%d%d%d\n", z(ar), z(ca), z("ab"), z(1)); printf("%d%d\n", y(ar), x(1)); printf("%d%d%d%d\n", cs.f(1L), cs.f(1), s.f(1L), cs.g(1L, 1)); printf("%d%d%d%d\n", s.g(1, 1), s.h(1.5), s.i("a"), s.i(1)); return 0; }
