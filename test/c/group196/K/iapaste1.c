/* a name that ## makes of the program's words, and one that a macro of the program holds */
#include <emmintrin.h>
#include <stdio.h>
#define OP(o, w) _mm_##o##_epi##w
#define PUT(p, v) _mm_storeu_si128((__m128i *)(p), v)
int main(void) { int r[4]; __m128i a = _mm_set1_epi32(7), b = _mm_setr_epi32(1, 2, 3, 4); PUT(r, OP(add, 32)(a, OP(sub, 16)(b, a))); printf("%d %d %d %d\n", r[0], r[1], r[2], r[3]); return 0; }
