#include <stdio.h>
int main(void) { long b = 7L % 0; long c = 9L / 0; printf("a\n"); b = c; (void)b; return 0; }
