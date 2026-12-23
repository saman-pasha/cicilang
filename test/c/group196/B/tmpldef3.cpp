/* ... a static local, if constexpr's branches and a lambda (1.6.196) */
#include <stdio.h>
int help(int);
template <class T> int str(T t) {
  int s = 0;
  s += 2.5;
  printf("%d\n", "x");
  auto f = [](int k) { signed char c = 300; return c + k; };
  static signed char st = 301;
  if constexpr (sizeof(T) > 2) { signed char z = 302; s += z; } else { signed char y = 303; s += y; }
  if constexpr (sizeof(int) > 2) { signed char z = 304; s += z; } else { signed char y = 305; s += y; }
  return s + f(2) + st + (int)t;
}
int main() { return (int)str(3) + (int)str('c'); }
template <class T> int calls(T t) {
  int a[2] = {1, 2};
  a[5] = 3;
  switch (help(3)) {
  case 1: return 2.5;
  default: break;
  }
  return a[0] + (int)t;
}
template <class T> int calls2(T t) { typedef T U; U u = 300; signed char c = 306; const int n = t; signed char d = n; return u + c + d; }
template <class T> int past(T t) {
  signed char a = 307;
  return 1;
  signed char b = 308;
  return a + b;
}
