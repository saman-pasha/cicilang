// ... of arrays of class objects, each element copied and destroyed once
extern "C" int printf(const char *, ...);
struct T { int v; T(int x = 0) : v(x) { printf("make %d\n", v); } T(const T &o) : v(o.v + 10) { printf("copy %d\n", v); } ~T() { printf("end %d\n", v); } };
struct P { int a; char b; };
constexpr int f() { int m[2][2] = {{1, 2}, {3, 4}}; auto [a, b] = m; auto &[c, d] = m; c[0] = 7; return a[0] * 1000 + b[1] * 100 + m[0][0] * 10 + d[0]; }
static_assert(f() == 1473);
int main() {
  T m[2][2] = {{1, 2}, {3, 4}};
  {
    auto &[a, b] = m;
    b[0].v = 5;
    auto [c, d] = m;
    printf("%d %d %d\n", c[1].v, d[0].v, a[0].v);
  }
  P p[2][2] = {{{1, 'a'}, {2, 'b'}}, {{3, 'c'}, {4, 'd'}}};
  auto [x, y] = p;
  y[1].a = 40;
  const auto [cx, cy] = p;
  [[maybe_unused]] auto &[rx, ry] = p;
  printf("%d %d %c %c %d\n", y[1].a, p[1][1].a, x[1].b, cy[0].b, ry[1].a);
  auto g = [&] { auto &[i, j] = p; i[0].a = 11; return j[0].a; };
  printf("%d %d\n", g(), p[0][0].a);
  return 0;
}
