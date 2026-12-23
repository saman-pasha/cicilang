#include <stdio.h>
#define LIB_WIDTH 8
#define LIB_API static inline
#define LIB_IMPLEMENTATION
#define SMALL_N 7
#define LIB_SMALL (SMALL_N * 2)
#include <lib1.h>
#ifdef LIB_IMPLEMENTATION
#define ST 1
#else
#define ST 0
#endif
int main(void) { printf("%d %d %d\n", lib_get_8(3), lib_size, ST); return 0; }
