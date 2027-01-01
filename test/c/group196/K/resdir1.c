#include <cpuid.h>
#include <stdio.h>
int main(void) { unsigned a, b, c, d; int r = __get_cpuid(1, &a, &b, &c, &d); __cpuid(0, a, b, c, d); printf("%d %d %d\n", r, a > 0, __get_cpuid_max(0, 0) == a); return 0; }
