#include <stdio.h>
#include <string.h>
struct S {
  int a;
  template <class U> int m(U u) { U c = 301.5; return (int)c + (int)u; }
};
template <class T> struct Box {
  T v;
  int g() { T c = 302.5; return c; }
  int h(T t) { T c = t ? 303.5 : 1; return c; }
};
int before() { signed char c = 290; return c; }
template <class T> int f(T t) {
  T e = 2.5; T z = 3.5;
  if (t == 1) { T w = 4.5; e += w; }
  return (int)t + (int)e + (int)z;
}
int between() { signed char c = 291; return c; }
template <class T> int outer(T t) { return f(t) + 1; }
template <class T> T dd(T t) { T u = t; printf("%d\n", u); memset(&u, 0, sizeof(&u)); return u; }
template <int N> int ov() { char b[N]; memset(b, 0, 10); return b[0]; }
template <class T, int N> int two(T (&a)[N]) {
  auto k = [&](auto n) { T q = 5.5; memset(a, 0, sizeof(a) + N); return n + q; };
  return k(1) + k(2L);
}
int main() {
  S s; Box<int> b; int ar[2];
  auto g = [](auto a) { signed char c = 301; return c + a; };
  int r = g(1) + g(2L);
  return r + f(1) + f(2.5) + outer('c') + s.m(1) + b.g()
    + b.h(1) + (int)dd(1L)
    + (int)dd(1.0f) + ov<4>() + ov<16>() + two(ar);
}
