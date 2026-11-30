// a template's call that no argument makes dependent binds where the template is defined, and a call on a later line of its
// statement sees what its statement saw (1.6.73)
#include <cstdio>
int later(double) { return 1; }
template <class T> int f(T) { return later(1); }
template <class T> struct W { int m() { return later(2); } };
int g() { return later(3); }
int g2() {
  int r =
      later(1);
  return r;
}
int h() {
  return 10 *
    later(2);
}
int k(int c) {
  if (c)
    return later(3);
  for (int i = 0; i < 1; i++)
    c = later(
      4) + c;
  return c;
}
int later(int) { return 2; }
int main() { W<int> w; std::printf("%d %d %d %d %d %d %d\n", f(0), w.m(), g(), g2(), h(), k(1), k(0)); return 0; }
