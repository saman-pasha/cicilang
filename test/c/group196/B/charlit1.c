#include <stdio.h>
#define FIRST(x, y) y
#define STR(x) #x
int main(void) {
  int n = FIRST('', 1) + FIRST('', 20);
  printf("%d\n", n);
  puts(STR('') "x" STR(''));
  puts(STR('' a ''));
  return 0;
}
