#include <stdio.h>
#ifndef V
#define V 0
#endif
#ifndef W
#define W 0
#endif
int main(void) { printf("%d %d %ld\n", V, W, __STDC_VERSION__); return 0; }
