#include <stdio.h>
int f1(int a) {
  for (int i = 0; i < a; i++)
    printf("%d\n", i);
  return 0;

static int f2(int b) {
  return b;
}
struct s { int a; };
static struct s g;
int main(void) {
  struct s k = g;
  return f2(k.a);
}
