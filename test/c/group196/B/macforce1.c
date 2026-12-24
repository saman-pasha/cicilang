#include <stdio.h>
#define SAY(x) printf("%s\n", x)
int main(void) {
  int n = 3;
  SAY(n);
  return 0;
}
#undef SAY
