// FLAGS: -std=c23
int a = 1'000'000;
#define S(x) #x
#include <stdio.h>
int main(void) { printf("%d %s\n", a, S(1'000'0)); return 0; }
