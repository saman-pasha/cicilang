extern "C" int printf(const char *, ...);
template <class T> int o(T *p, T v) { return 1; }
template <class T, class U> int o(T p, U v) { return 2; }
template <class T> int q(const T *p) { return 3; }
template <class T> int q(T *p) { return 4; }
template <class T> int r(T *p, T v) { return 5; }
int r(...) { return 6; }
struct K { int z; int y[2]; int f() const { return o(&z, 1) * 100 + o(y, 1) * 10 + q(&z); } int f() { return o(&z, 1) * 100 + o(y, 1) * 10 + q(&z); } };
int main() { K k = {}; const K &ck = k; printf("%d %d %d\n", k.f(), ck.f(), o(&ck.y[1] - 1, 1)); int x = 1; const int y = 2; volatile int z = 3; const int *cp = &y;
  printf("%d %d %d %d\n", o(&x, 1), o(&y, 2), o(&z, 3), o(cp, 4)); printf("%d %d %d\n", q(&x), q(&y), q(&z)); printf("%d %d\n", r(&x, 1), r(&y, 2)); return 0; }
