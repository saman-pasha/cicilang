#include <stdio.h>
#include "clink4.h"
int f(double x) { return 100; }
int k(int a, int b) { return a + b; }
int main() { printf("%d %d %d %d\n", f(1), f(1.5), k(1), k(1, 2)); }
extern "C" int f(int x) { return x; }
extern "C" int k(int x) { return x * 10; }
