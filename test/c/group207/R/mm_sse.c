#include <stdio.h>
#include <mm_sseh2.h>
int main(void) { __m128i a = _mm_set_epi32(1, 2, 3, 4); a = rot(a, 4); printf("%d ", hsum(a)); a = rot3(a); int k[4]; _mm_storeu_si128((__m128i *)k, a); printf("%d %d %d %d\n", k[0], k[1], k[2], k[3]); return 0; }
