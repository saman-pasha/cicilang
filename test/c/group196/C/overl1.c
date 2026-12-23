#include <stdio.h>
#define OV __attribute__((overloadable))
int OV f(int x) { return x; }
int OV f(double x) { return 100; }
float OV f(char *x) { return 7; }
struct S { int a; }; enum E { A, B };
static int OV g(struct S s) { return s.a; } static int OV g(struct S *s) { return s->a + 1; } static int OV g(const char *s) { return s[0]; }
static int OV g(void) { return 9; } static int OV g(int a, ...) { return a; } static int OV g(int a, int b) { return a * b; }
OV long h(long); OV int h(int x) { return x > 3 ? h((long)x) : 1; } OV long h(long y) { return y + 5; } OV unsigned h(unsigned char c) { return 77; }
OV int m(const int *p) { return 1; } OV int m(int *p) { return 2; } OV int m(void *p) { return 3; } OV int m(int (*fp)(int)) { return 4; }
int n(int x) { return 11; } OV int n(double x) { return 12; }
OV int pi(char *p) { return 21; } OV int pi(int a) { return 22; } OV int pv(int *p) { return 23; } OV int pv(double d) { return 24; }
static int ret1(int (*f)(int)) { return f(7); } OV int hd(int a) { return a + 30; } OV int hd(double a) { return 0; } static int (*rf(void))(int) { return hd; }
int one(int x) { return x; }
int main(void) { struct S s = {3}; const int ci = 1; int i = 2; float fl = 1; char c = 2; short sh = 3; unsigned char uc = 1; long arr[2];
  printf("%d %d %d %d %d %d\n", f(1), f(1.0), (int)f("a"), f(fl), f(c), f(A));
  printf("%d %d %d %d %d %d\n", g(s), g(&s), g("A"), g(), g(1, 2, 3), g(3, 4));
  printf("%d %ld %u %d\n", h(2), h(4L), h(uc), h(sh)); printf("%d %d %d %d %d\n", m(&ci), m(&i), m(arr), m(one), m(&one));
  printf("%d %d\n", n(1), n(1.5)); void *vp = &i; int *ip = &i; printf("%d %d %d %d\n", pi((char *)0), pv(vp), ret1(hd), rf()(3)); (void)ip; printf("%zu %zu\n", sizeof(f("a")), sizeof(h(1L))); printf("%s\n", __func__); return 0; }
