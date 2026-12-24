#define __STDC_WANT_LIB_EXT1__ 1
#include <stdio.h>
#undef NULL
#define NULL 7
#include <stddef.h>
rsize_t r; int n = NULL == 0;
#undef NULL
#include <stddef.h>
#ifdef NULL
#error defined again
#endif
int main(void) { printf("%zu %d\n", sizeof r, n); return 0; }
