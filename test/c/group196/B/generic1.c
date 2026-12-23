int f(int c, int *a, char *b) { return _Generic(c ? a : b, int *: 1, void *: 2, default: 3); }
int g(int c, int *a) { return _Generic(c ? a : 1, int *: 1, default: 3); }

#include <stdlib.h>
int h(long l, double d) { return _Generic(abs(l), int: 1, default: 2) + _Generic(abs(d), int: 1, default: 2); }

int main(void) { return 0; }
