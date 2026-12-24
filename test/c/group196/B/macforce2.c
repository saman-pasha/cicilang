#include <stdio.h>
#define SAY(x) printf("%s\n", x)
int f(void) { SAY(1); return 0; }
#undef SAY
#define SAY(x) printf("%d\n", x)
int g(void) { SAY("a"); SAY(1); return 0; }
int main(void) { return f() + g(); }
