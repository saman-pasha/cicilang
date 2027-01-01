// auto declarators that deduce one type, beside 1.6.73's rules, and lists whose arrays of two bounds decay to one type
#include <cstdio>
#include <initializer_list>
int g = 1, h = 2;
auto ga = 3, gb = 4;
int arr[3] = {1, 2, 3}, brr[5] = {0};
int f1(int x) { return x + 1; }
int f2(int x) { return x + 2; }
int main() {
  auto s = "x", t = "yy";
  auto a = 1, &r = a;
  auto p = &g, q = &h;
  auto u = arr, v = brr;
  auto fp = f1, fq = f2;
  const int ci = 5; auto w = ci, z = 6;
  auto c1 = 'a', c2 = 'b';
  auto il = {"a", "bb"};
  auto im = {arr, brr};
  r = 7;
  std::printf("%s %s %d %d %d %d %d %d %d %d %d %c%c %d\n", s, t, a, *p, *q, u[1], v[0], fp(1), fq(1), w, z, c1, c2, ga + gb);
  std::printf("%d %s %d %d\n", (int)il.size(), *(il.begin() + 1), (*im.begin())[1], (*(im.begin() + 1))[0]);
  return 0;
}
