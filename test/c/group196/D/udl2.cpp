#include <cstdio>
constexpr int operator""_n(const char *s) { int n = 0; while (s[n]) n++; return n; }
int main() {
  printf("%d %d\n", 0x10_n, 16_n);
  printf("%d %d\n", 16_n, 0x10_n);
  printf("%d %d %d\n", 1'6_n, 020_n, 0x00010_n);
  return 0;
}
