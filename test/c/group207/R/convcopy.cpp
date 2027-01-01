#include <cstdio>
struct Plain { int x; Plain(int a) : x(a) {} };
struct Both { int v; operator int() const { return v; } operator Plain() const { return Plain(v + 100); } };
struct A { Plain p; int k; };
struct M { Plain p = Both{4}; };
static void f(Plain p = Both{5}) { std::printf("f %d\n", p.x); }
static void h(Plain p) { std::printf("h %d\n", p.x); }
Plain g = Both{8};
int main() {
  Plain a[] = {Both{1}};
  A b = {Both{2}, 3};
  const Plain &r = Both{7};
  M m; f(); h(Both{6});
  std::printf("%d %d %d %d %d\n", a[0].x, b.p.x, r.x, m.p.x, g.x);
  return 0;
}
