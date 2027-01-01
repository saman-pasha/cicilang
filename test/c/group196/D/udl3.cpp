#include <cstdio>
constexpr int operator""_n(const char *s) { int n = 0; while (s[n]) n++; return n; }
#define X 0x10_n
int main() {
  printf("%d\n", X);
  return 0;
}
