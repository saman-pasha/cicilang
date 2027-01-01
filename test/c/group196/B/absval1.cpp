// std::abs over <cstdlib> alone, whose fabs is libc++'s overload of a float, and a function before a template of the same parameters (1.6.196)
#include <cstdlib>
extern "C" int printf(const char *, ...);
double d = -3.5;
int f(int x) { return x; }
template <class = int> int f(int x) { return -x; }
template <class T> int g(T x) { return -1; }
int g(int x) { return 1; }
int main() {
  volatile double v = -9.25; unsigned char uc = 3;
  double e = std::abs(d), x = __builtin_fabs(v); float q = std::abs(-2.5f); long double l = std::abs(-1.5L); int i = std::abs(-3); long k = std::abs(-4L); long long m = std::abs(-5LL);
  printf("%g %g %g %Lg %d %ld %lld\n", e, x, q, l, i, k, m);
  printf("%d %d %d %d\n", f(3), f(uc), g(3), g(uc));
  return 0;
}
