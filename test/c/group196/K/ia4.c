/* AVX-512's masked and 512 bit forms, made and not run */
#include <immintrin.h>
__m512i add(__m512i a, __m512i b) { return _mm512_add_epi32(a, b); }
__m512i madd(__m512i s, __mmask16 k, __m512i a, __m512i b) { return _mm512_mask_max_epi32(s, k, a, b); }
__m512 rnd(__m512 a, __m512 b) { return _mm512_add_round_ps(a, b, _MM_FROUND_TO_ZERO | _MM_FROUND_NO_EXC); }
__mmask16 cmp(__m512i a, __m512i b) { return _mm512_cmp_epi32_mask(a, b, _MM_CMPINT_LT) & _mm512_cmpeq_epu32_mask(a, b); }
__m512d perm(__m512d a) { return _mm512_permutex_pd(a, 0x4e); }
__m256i mask256(__m256i s, __mmask8 k, __m256i a) { return _mm256_mask_shuffle_epi32(s, k, a, 0x1b); }
void sto(void *p, __mmask16 k, __m512i a) { _mm512_mask_storeu_epi32(p, k, a); _mm512_mask_compressstoreu_epi32(p, k, a); }
int red(__m512i a) { return _mm512_reduce_add_epi32(a) + _mm512_reduce_max_epi32(a); }
__m512i tern(__m512i a, __m512i b, __m512i c) { return _mm512_ternarylogic_epi32(a, b, c, 0x96); }
int main(void) { return 0; }
