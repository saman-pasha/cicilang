// Structured bindings of an array and over an array's range-based for (1.6.108; [dcl.struct.bind]/2, [stmt.ranged]): each name its
// element, by a copy, a reference and a const reference; `bindings_of(arr(...))' and `not_checked 'range_for'' until 1.6.108
#include <cstdio>
struct P { int a, b; };
int main() {
  int a[2] = {3, 4}; double d[3] = {1.5, 2.5, 3.5};
  auto [x, y] = a; auto &[p, q] = a; p = 9; const auto &[u, v, w] = d;
  x += 1;
  P ps[3] = {{1, 2}, {3, 4}, {5, 6}}; int r = 0; int pairs[2][2] = {{7, 8}, {9, 10}};
  for (auto [s, t] : ps) r += s * t;
  for (auto &[s, t] : ps) { s += 1; t = s; }
  for (const auto &[s, t] : pairs) r += s - t;
  std::printf("%d %d %d %d %g %g %d %d %d", x, y, a[0], q, u + w, v, r, ps[0].a, ps[2].b); std::putchar(10);
  return 0;
}
