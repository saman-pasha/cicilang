// A RANGE-FOR OVER AN ARRAY THAT A CALL GIVES BY REFERENCE (1.6.159): a member function's and a free function's, the loop's
// variable a reference that writes the array, a const reference and a copy
#include <cstdio>
struct S { int b[3] = {4, 5, 6}; int (&get())[3]; };
int (&S::get())[3] { return b; }
int g[3] = {1, 2, 3};
int (&gr())[3] { return g; }
int main() {
  S s; int t = 0;
  for (auto &x : s.get()) { x += 1; t += x; }
  for (const int &x : gr()) t += x;
  for (int x : s.get()) t += x * 10;
  for (auto &x : gr()) x *= 2;
  std::printf("%d %d %d %d\n", t, s.b[0], g[2], s.b[2]);
  return 0;
}
