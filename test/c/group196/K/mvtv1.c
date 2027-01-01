#include <stdio.h>
__attribute__((target_version("default"))) int f(void) { return 1; }
__attribute__((target_version("sve"))) int f(void) { return 2; }
int main(void) { printf("%d\n", f() > 0); return 0; }
