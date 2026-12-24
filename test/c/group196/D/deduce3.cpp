extern "C" int printf(const char *, ...);
template <class T> int o(T *p, T v) { return 1; }
template <class T, class U> int o(T p, U v) { return 2; }
template <class T> int q(const T *p) { return 3; }
template <class T> int q(T *p) { return 4; }
template <class T> int r(T *p, T v) { return 5; }
int r(...) { return 6; }
int main() { int x = 1; const int y = 2; volatile int z = 3; const int *cp = &y;
  printf("%d %d %d %d\n", o(&x, 1), o(&y, 2), o(&z, 3), o(cp, 4)); printf("%d %d %d\n", q(&x), q(&y), q(&z)); printf("%d %d\n", r(&x, 1), r(&y, 2)); return 0; }
