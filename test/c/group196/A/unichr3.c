int a;
#define N 5
#if N == 5　
int b = N;
#endif
 # undef N
#include <stddef.h>
int c = N;
