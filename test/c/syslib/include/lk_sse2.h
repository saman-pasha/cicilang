#ifndef LK_SSE2
#define LK_SSE2
#include <lk_sse.h>
static inline __m128i rot3(__m128i x) { return _mm_add_epi32(rot(x, 3), _mm_set1_epi32(7)); }
#endif
