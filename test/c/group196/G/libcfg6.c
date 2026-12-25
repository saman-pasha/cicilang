#include <stdio.h>
#undef LIB_SMALL
#define LIB_WIDTH 8
#define LIB_API static
#define LIB_IMPLEMENTATION
#include <lib1.h>
int main(void) { printf("%d %d\n", lib_get_8(3), lib_size); return 0; }
