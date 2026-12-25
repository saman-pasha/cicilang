/* #include_next in the file itself is an #include, which searches the file's directory first (1.6.218) */
#include_next "inctypo2.h"
#include_next <incnext1.h>
#include <stdio.h>
int main(void) { printf("%d %d %d\n", TWO, V, W); return 0; }
