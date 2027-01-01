#include <stdio.h>
#include <sys/types.h>
#include <stdlib.h>
int main(void) { u_int x = 3; compat_t y = 4; size_t n = 5; printf("%u %d %zu %d\n", x, y, n, abs(-3)); return 0; }
