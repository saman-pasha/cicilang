#include <stdlib.h>
int g(void) { return 1; }
int f(int *p) { return abs(p); }
int h(void) { int a[3] = {0}; return abs(a); }
int k(void) { return abs(g); }
int main(void) { return 0; }
