#include <stdio.h>
#define EI(c) __attribute__((enable_if(c, "no")))
#define OV __attribute__((overloadable))
int OV f(int x) EI(x > 5) { return 1; }
int OV f(int x) { return 2; }
int OV s(const char *p) EI(__builtin_strlen(p) > 3) { return 1; }
int OV s(const char *p) { return 2; }
int only(int x) EI(x > 0) { return x; }
int main(void) { int z = 9; printf("%d %d %d\n", f(6), f(5), f(z)); printf("%d %d\n", s("abcd"), s("a")); printf("%d\n", only(4)); return 0; }
