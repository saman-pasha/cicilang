// C++20's volatile structured bindings, and bindings over an array in a template (1.6.185)
#include <cstdio>
struct S { int a, b; };
S make() { return S{7, 8}; }
template <class T> int sum2(T &a) { auto [x, y] = a; return x + y; }
template <class T> int first(T a) { auto [x, y] = a; return x; }
int main() {
  S s{1, 2};
  volatile auto [k, m] = s;
  const volatile auto [p, q] = s;
  volatile auto [r, t] = make();
  int arr[2] = {5, 6};
  volatile auto [x, y] = arr;
  if (volatile auto [u, w] = s; u == 1) printf("if %d\n", w);
  printf("%d %d %d %d %d %d %d %d\n", k, m, p, q, r, t, x, y);
  volatile auto &[ra, rb] = s; ra = 3; rb = rb + 1;
  printf("%d %d\n", s.a, s.b);
  int r1 = sum2(arr); arr[0] = 9;
  printf("%d %d %d %d\n", r1, sum2(arr), first(s), arr[0]);
  return 0;
}
