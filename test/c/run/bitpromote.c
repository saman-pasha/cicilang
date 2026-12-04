// A bit-field's value is promoted by its width (1.6.106; C17 6.3.1.1/2, [conv.prom]/5, as clang has it): one narrower than an
// int is an int -- an unsigned one, a long one, an enum's, a bool's, an unsigned char's --, one of an int's width an int or an
// unsigned int by its sign, and a wider one keeps its type. `unsigned w : 3' holding 6 was an unsigned int, `w > -1' false.
#include <stdio.h>
#include <stdbool.h>
enum U { big = 5, two = 2 };
struct B { unsigned w : 3; int s : 3; unsigned long long q : 40; unsigned v : 32; int i : 32; long l : 3; enum U u : 3; bool f : 1; unsigned char c : 2; };
int main(void) {
  struct B b = {6, -2, 5, 7, -1, 3, two, 1, 3}, *p = &b;
  printf("%d %d %d %d %d\n", b.w > -1, b.w - 7 < 0, b.q > -1, b.v > -1, b.i < 0);
  printf("%d %d %d %d %d\n", p->w - 7 < 0, b.s - 1, b.l - 4 < 0, b.u - 3 < 0, b.f - 2 < 0);
  printf("%d %ld %d %d\n", (int) sizeof(b.w + 0), (long) (b.c - 4), -b.w < 0, ~b.w < 0);
  return b.w > -1 ? 0 : 1;
}
