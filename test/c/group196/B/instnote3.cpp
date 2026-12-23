// the order of an instance's words: what Sema holds to the body's end, and a lambda's of the body (1.6.196)
#include <string.h>
template <class T> int f(T t) {
  T c = 2.5;
  t == 1;
  T d = 3.5;
  return (int)(c + d);
}
template <class T, int N> int g(T (&a)[N]) {
  T e = 4.5;
  auto k = [&](auto n) { T q = 5.5; memset(a, 0, sizeof(a) + N); n == 2; return n + q; };
  T h = 6.5;
  h == 3;
  return k(1) + e;
}
template <class T> int o(T t) {
  T x = 7.5;
  auto l = [](T u) { T y = 8.5; u == 4; return y; };
  t == 5;
  return l(t) + x;
}
int main() { int ar[2]; return f(1) + g(ar) + o(2) + o(3L); }
