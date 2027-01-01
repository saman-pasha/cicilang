/* GNU's case ranges (1.6.79): ranges of fewer than 65 values and longer ones, negative, unsigned, empty and of a char */
#include <stdio.h>
int cls(int c) {
  switch (c) {
  case 0 ... 9: return 1;
  case 10 ... 200: return 2;
  case -5 ... -1: return 3;
  case 300: return 4;
  case 9 + 300 ... 8 + 300: return 9;
  default: return 0;
  }
}
int ucls(unsigned u) {
  switch (u) {
  case 0 ... 100: return 1;
  case 4000000000u ... 4294967295u: return 2;
  default: return 0;
  }
}
int main(void) {
  int s = 0;
  for (int i = -10; i < 400; i++) s = s * 7 % 1000003 + cls(i);
  printf("%d %d %d %d %d %d\n", s, cls(5), cls(150), cls(-3), ucls(50), ucls(4100000000u));
  char ch = (char)120;
  switch (ch) { case (char)100 ... (char)127: printf("hi\n"); break; default: printf("lo\n"); }
  return 0;
}
