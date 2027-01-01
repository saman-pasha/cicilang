/* gccmodes.c (1.6.103): GCC's mode attribute gives the type of the mode's size -- QI, HI, SI, DI, TI, byte, word and
   pointer an integer of the base's sign, SF and DF a float and a double --, in the file, in its own header read
   preprocessed and in glibc's register_t; and each value wraps at its size, as clang's does */
#include <stdio.h>
#include <sys/types.h>
#include "gccmodes.h"
typedef int s8 __attribute__((mode(QI)));
typedef unsigned u8 __attribute__((mode(QI)));
typedef int s16 __attribute__((mode(HI)));
typedef long s32 __attribute__((mode(SI)));
typedef int s64 __attribute__((mode(DI)));
typedef unsigned u128 __attribute__((mode(TI)));
typedef int sbyte __attribute__((mode(byte)));
typedef unsigned uword __attribute__((mode(word)));
typedef int sptr __attribute__((mode(pointer)));
typedef double f32 __attribute__((mode(SF)));
typedef float f64 __attribute__((mode(DF)));
char cq __attribute__((mode(QI)));
long obj __attribute__((mode(HI)));
int main(void) {
    s8 a = 127; u8 b = 255; s16 c = 32767; u128 big = 1; f32 x = 1.0f / 3; f64 y = 1.0 / 3;
    a++; b++; c++; big <<= 100;
    obj = 70000;
    printf("%zu %zu %zu %zu %zu %zu %zu %zu %zu\n", sizeof(s8), sizeof(u8), sizeof(s16), sizeof(s32), sizeof(s64), sizeof(u128), sizeof(sbyte), sizeof(uword), sizeof(sptr));
    printf("%zu %zu %zu %zu\n", sizeof(f32), sizeof(f64), sizeof(cq), sizeof(obj));
    printf("%d %d %d %d %d\n", (int)a, (int)b, (int)c, (int)obj, (int)(big >> 99));
    printf("%.9g %.17g\n", (double)x, y);
    printf("%zu %zu %zu %zu\n", sizeof(hi8), sizeof(hu16), sizeof(hword), sizeof(register_t));
    printf("%d\n", (int)(uword)-1 == -1 && (uword)-1 > 0);
    return 0;
}
