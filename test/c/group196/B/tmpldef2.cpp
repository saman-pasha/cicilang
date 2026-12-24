/* ... in a header, a namespace, a class template's and a class's members, one that nothing instantiates (1.6.196) */
#include <stdio.h>
#include "tmpldef2.h"
namespace ns {
enum E { A1, B1 };
int glob = 3;
int help(int k) { return k; }
template <class T, int N> struct Box {
  T t;
  int count;
  static int sm(int k) { signed char c = 301; return c + k; }
  int m(int z) {
    signed char c = 302;
    count = 2.5;
    int count2 = 3.5;
    return c + z + count2;
  }
  int n();
  template <class U> int tm(U u) { unsigned char q = 999; return q + (int)u; }
};
template <class T, int N> int Box<T, N>::n() {
  signed char d = 303;
  glob = 4.5;
  return d + N;
}
template <class T> int never(T t) {
  signed char e = 304;
  int a[2] = {1, 2};
  a[5] = 3;
  if (t)
    return 1.5;
  switch (help(3)) {
  case 1: return 2.5;
  default: break;
  }
  for (auto x : a) { signed char g = 305; e += g + x; }
  while (e) { e = 306; }
  try { signed char h = 307; e += h; } catch (int i) { signed char j = 308; e += j + i; } catch (...) { signed char k = 309; e += k; }
  return e;
}
struct Plain {
  int v;
  template <class U> int pt(U u) { signed char c = 310; v = 1.25; return c + (int)u; }
};
}
int main() {
  ns::Box<int, 3> b;
  b.t = 1; b.count = 2;
  ns::Plain p;
  return b.m(2) + b.n() + b.tm(3) + ns::Box<char, 2>::sm(2) + p.pt(3) + hh(2);
}
