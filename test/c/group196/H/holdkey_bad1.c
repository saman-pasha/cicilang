/* the element that held the ended local's address, read */
#include <stdio.h>
int main(void) { int a = 1; int *v[2] = { &a, 0 }; { int b = 2; v[1] = &b; } printf("%d\n", *v[1]); return 0; }
