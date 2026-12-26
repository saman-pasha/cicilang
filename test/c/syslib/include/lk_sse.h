#ifndef LK_SSE
#define LK_SSE
#include <emmintrin.h>
static inline __m128i rot(__m128i x, int r) { return _mm_or_si128(_mm_slli_epi64(x, r), _mm_srli_epi64(x, 64 - r)); }
static inline int hsum(__m128i x) { __m128i h = _mm_add_epi32(x, _mm_srli_si128(x, 8)); h = _mm_add_epi32(h, _mm_srli_si128(h, 4)); return _mm_cvtsi128_si32(h); }
#endif
