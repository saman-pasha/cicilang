#include <stdio.h>
struct S { int a : 9; }; struct S s1 = {{85.0}};
int main(void) { printf("%d\n", s1.a); return 0; }
