/* -fsanitize=safe-stack (1.6.214): the arrays on a stack of their own */
#include <stdio.h>
#include <string.h>
int sum(const char *s) { char b[64]; strcpy(b, s); int n = 0; for (int i = 0; b[i]; i++) n += b[i]; return n; }
int main(void) { int a[3] = { 1, 2, 3 }; int *p = a; printf("%d %d\n", sum("abc"), p[2]); return 0; }
