#include <cstdio>
struct C2 { int v = 4; operator int() const { return v; } };
struct C6 { int v = 4; operator int &() { return v; } };
struct C7 { int v = 4; operator const int *() const { return &v; } };
int f(int &&) { return 1; } int f(short) { return 2; }
int g(double) { return 1; } int g(int) { return 2; }
int h(int &) { return 1; } int h(long) { return 2; }
int k(const int *) { return 1; } int k(const void *) { return 2; } int k(bool) { return 3; }
int m(int, double, C2) { return 1; } int m(int, int, C2) { return 2; }
struct M { int f(double, int &&) { return 1; } int f(char, short) { return 2; } };
int main() { C2 a; C6 b; C7 c; M o;
  printf("%d %d %d %d\n", f(a), g(a), h(b), g(b)); printf("%d %d\n", k(c), m({1}, a, a)); printf("%d\n", o.f({1}, a)); }
