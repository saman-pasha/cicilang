#include <stdio.h>
#include "incin1.h"
struct s {
#include "incin1.h"
  int a;
};
int main(void) {
#include "incin1.h"
  struct s v = { 3 }; gx = 4;
  int t[] = {
#include "incin1.h"
    1, 2 };
  printf("%d %d %zu\n", v.a, gx, sizeof t / sizeof *t);
  return 0;
}
