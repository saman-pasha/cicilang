#include <stdio.h>
struct W { virtual int f(int) { return 1; } virtual int g(const char *) { return 2; } virtual int h(int) const { return 3; } virtual int k(int, long) { return 4; } virtual ~W() {} };
struct W1 : W { int f(char) { return 10; } int g(char *) { return 20; } int h(int) { return 30; } int k(long, int) { return 40; } };
struct W2 : W { int f(const int) { return 100; } int g(const char *) { return 200; } int h(int) const { return 300; } int k(int, long) { return 400; } };
struct W3 : W { virtual int h(int) { return 31; } }; struct W4 : W1 { int f(int) { return 1000; } int h(int) const { return 3000; } };
int all(W &w) { return w.f(1) + w.g("") + w.h(1) + w.k(1, 1); }
int main() { W w; W1 a; W2 b; W3 c; W4 d; printf("%d %d %d %d %d\n", all(w), all(a), all(b), all(c), all(d)); printf("%d %d\n", a.f(1) + a.h(1), c.h(1)); }
