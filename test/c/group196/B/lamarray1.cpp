#include <cstdio>
struct P { int a, b; };
int main() {
  char b[4] = "abc"; int m[2][3] = { { 1, 2, 3 }, { 4, 5, 6 } }; P ps[2] = { { 1, 2 }, { 3, 4 } };
  auto f = [b]() mutable { b[0] = 'X'; return (int)sizeof(b) + b[0]; };
  auto g = [=]() { return (int)sizeof(b) + (int)sizeof(m) + m[1][2] + ps[1].b; };
  int r = f(), r2 = f(); b[1] = 'Y'; m[1][2] = 100; ps[1].b = 50;
  printf("%d %d %s %d\n", r, r2, b, g());
  auto h = [b] { for (char c : b) printf("%c", c); printf("\n"); return b[1]; };
  auto h2 = h; b[1] = 'Q'; h(); printf("%c %c\n", h2(), b[1]);
  auto k = [q = b]() { return sizeof(q); }; printf("%d %d\n", (int)k(), (int)sizeof(f));
  return 0;
}
