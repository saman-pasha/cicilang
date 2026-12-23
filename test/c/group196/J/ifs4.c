// an operand that `||' does not evaluate divides by zero with no word (1.6.196; C17 6.5.14/4)
#include <stdio.h>
#if 1 || 1 / 0
int a = 1;
#else
int a = 2;
#endif
#if 0 && 1 % 0
int b = 2;
#else
int b = 1;
#endif
#if 1 ? 2 : 3 / 0
int c = 1;
#endif
#if (0 && 1 / 0) + 1 == 1
int d = 1;
#endif
int main(void) { printf("%d %d %d %d\n", a, b, c, d); return 0; }
