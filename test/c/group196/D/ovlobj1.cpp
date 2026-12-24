template <class T, int N> int x(T (&)[N]) { return 1; } template <class T> int x(T) { return 2; }
template <class T, int N> int y(T (&)[N]) { return 1; } template <class T> int y(const T *) { return 2; }
struct S { int f(int) const { return 1; } int f(long) { return 2; } int g(int, int) { return 1; } int g(long, int) const { return 2; } int h(int) const { return 1; } int h(double) { return 2; } };
int main() { int ar[3]; const int ca[2] = {}; S s; int k = x(ar);
  k += y(ca);
  k += s.f(1);
  k += s.g(1L, 1);
  k += s.h(1);
  k += s.g(1L, 1L);
  return k; }
