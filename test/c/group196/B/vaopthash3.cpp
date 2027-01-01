// #__VA_OPT__(...) is one string, and __VA_OPT__ beside ##, in macros whose text holds <, > and formats (1.6.205)
#include <stdio.h>
#define SO2(a, ...) #__VA_OPT__(<a>__VA_ARGS__ x)
#define CM(a, ...) (0 __VA_OPT__(+ (a < 3)))
#define PA(a, ...) a ## __VA_OPT__(1)
#define PB(a, ...) __VA_OPT__(a) ## 2
#define S(x) #x
#define W(...) S(__VA_ARGS__)
#define ST(...) #__VA_ARGS__
#define IN(f, ...) printf(#__VA_OPT__(f __VA_ARGS__) "\n")
int main(void) {
  int v = 5, v1 = 6;
  puts(SO2(1, 2)); puts(SO2(1,)); puts(W(1 < 2 < 3)); puts(ST(a < b > c)); puts(S(a < b < c));
  printf("%d %d %d %d\n", CM(1, 2), CM(1), PA(v, 1), PA(v));
  int e2 = PB(1, 1) + PB(, 2);
  IN(a < b < c, 4);
  return e2 != 14;
}
