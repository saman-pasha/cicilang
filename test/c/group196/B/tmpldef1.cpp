/* the words of a function template's own text at its definition, and what an instance says again (1.6.196, cpp_tdefs/1) */
#include <stdio.h>
void h(int);
void h(int) {}
struct S { int v; };
template <class T> int f(T t, int k) {
  signed char c = 300;
  int d = 1.5;
  h(2.5);
  printf("%d\n", "x");
  k == 3;
  k & 3 == 1;
  t & 3 == 1;
  unsigned char u = t;
  if (k = 2)
    d = 3;
  if (t = 2)
    d = 4;
  k << 40;
  int z = 1 / 0;
  for (int i = 0; i < 10; i++);
  bool b = "x" == nullptr;
  S s = {{3}};
  int w = {{4}};
  return c + d + (int)t + u + z + b + s.v + w;
}
template <class T> int g(T t) {
  signed char c = 400;
  return c + (int)t;
}
int main() {
  return f(1, 2) + f('c', 3);
}
template <class T> int br(T) { return {{1}}; }
template <class T> void bg(T) { h({1}); int x = {{2}}; (void)x; }
template <class T> void show(T t) { printf("%s\n", t); }
template <class T> void both(T) { printf("%d\n", "x"); }
void uses() { bg(1); br(2); show(1); show("a"); both(1); both(2.5); }
