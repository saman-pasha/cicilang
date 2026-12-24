#include <stdio.h>
int a = 3; typeof(a) b = 4;
int main(void) { asm("nop"); typeof(b) *p = &b; printf("%d %d\n", *p, (int)sizeof(typeof(a))); return 0; }
