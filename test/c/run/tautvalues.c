// The values of programs that clang builds with its warnings of 1.6.107 (comparisons that their operands fix, constant logical
// operands, addresses as truth values, sizeof of an array parameter): each comparison's value is the one its warning names.
#include <stdio.h>
struct S { int f; unsigned b : 3; };
int g(void);
int h(int v[4], int w[], char z[2][2]) { return (int)(sizeof(v) + sizeof w + sizeof(z) + sizeof(z[0])); }
int run(int argc) {
  int x = argc, r = 0; unsigned char c = 1; signed char sc = 2; _Bool bo = 1; struct S s = {1, 2}; int a[3] = {0}; float fl = 1.5f;
  r += x && 1; r += x && 2; r += x || 2; r += x || 1; r += x && 0; r += 1 && x; r += x && -1; r += bo && 5;
  r += x == x; r += x != x; r += x < x; r += x >= x; r += s.f == s.f; r += a[0] == a[0]; r += fl == fl; r += fl < fl;
  r += c == 256; r += 256 > c; r += c != -1; r += sc < -129; r += sc <= 127; r += bo == 2; r += s.b > 7; r += s.b == 8;
  r += (unsigned char)x == 300; r += g() == 0x100000000LL; r += (c & 1) == 2;
  if (a == 0) r++;
  if (a != 0) r++;
  if (&x == 0) r++;
  if (g == 0) r++;
  if (a) r++;
  if (g) r++;
  if (!a) r++;
  return r + h(a, a, 0);
}
int g(void) { return 1; }
int main(int argc, char **argv) {
  (void)argv;
  printf("%d %d %d\n", run(argc), run(argc + 1), run(0));
  return 0;
}
