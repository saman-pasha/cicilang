#include <cstdio>
constexpr int operator""_y(unsigned long long v) { return (int)v + 1; }
#define PLUS +
int main() {
  int _y = 5;
  int a = 1_y;
  int b = 1 PLUS _y;
  printf("%d %d\n", a, b);
  return 0;
}
