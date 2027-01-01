/* GCC's mode attribute of a vector mode, refused by name in the program's text (1.6.8; a scalar mode is a type since 1.6.103) */
#include <stdio.h>
typedef int v4 __attribute__((mode(V4SI)));
int main(void) { v4 a; (void)a; printf("%zu\n", sizeof(v4)); return 0; }
