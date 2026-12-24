/* SSE and SSE2's intrinsics, clang's own <emmintrin.h> over its builtins */
#include <stdio.h>
#include <emmintrin.h>
static void ps(const char *n, __m128 v) { float f[4]; _mm_storeu_ps(f, v); printf("%s %g %g %g %g\n", n, f[0], f[1], f[2], f[3]); }
static void pd(const char *n, __m128d v) { double f[2]; _mm_storeu_pd(f, v); printf("%s %g %g\n", n, f[0], f[1]); }
static void pi(const char *n, __m128i v) { unsigned i[4]; _mm_storeu_si128((__m128i *)i, v); printf("%s %x %x %x %x\n", n, i[0], i[1], i[2], i[3]); }
int main(void) {
  __m128 a = _mm_setr_ps(1, -5, 9, 16), b = _mm_setr_ps(4, 4, 2, 0.5f); __m128d c = _mm_setr_pd(2.25, -7), d = _mm_setr_pd(3, 3);
  __m128i x = _mm_setr_epi32(1, -2, 0x12345678, 4000000), y = _mm_setr_epi32(7, 3, -9, 70000);
  ps("max", _mm_max_ps(a, b)); ps("min", _mm_min_ps(a, b)); ps("sqrt", _mm_sqrt_ps(_mm_mul_ps(b, b))); ps("cmp", _mm_and_ps(_mm_cmplt_ps(a, b), b)); ps("shuf", _mm_shuffle_ps(a, b, _MM_SHUFFLE(3, 1, 2, 0)));
  ps("hi", _mm_movehl_ps(a, b)); ps("unpack", _mm_unpackhi_ps(a, b)); ps("ss", _mm_max_ss(a, b)); ps("cvt", _mm_cvtepi32_ps(y));
  printf("%d %d %d %d\n", _mm_movemask_ps(a), _mm_cvtss_si32(b), _mm_cvttss_si32(a), _mm_comilt_ss(a, b));
  pd("max", _mm_max_pd(c, d)); pd("div", _mm_div_pd(c, d)); pd("shuf", _mm_shuffle_pd(c, d, 1)); pd("cmpge", _mm_and_pd(_mm_cmpge_pd(c, d), d)); pd("cvt", _mm_cvtps_pd(a));
  printf("%d %d\n", _mm_cvtsd_si32(c), _mm_movemask_pd(c)); pi("cvtpd", _mm_cvtpd_epi32(c)); pi("cvtps", _mm_cvttps_epi32(a));
  pi("sll", _mm_slli_epi32(x, 5)); pi("srl", _mm_srli_epi64(x, 9)); pi("sra", _mm_srai_epi16(x, 3)); pi("sllv", _mm_sll_epi16(x, _mm_cvtsi32_si128(4))); pi("bytes", _mm_slli_si128(x, 5)); pi("bytes", _mm_srli_si128(x, 11));
  pi("shuf", _mm_shuffle_epi32(x, _MM_SHUFFLE(0, 3, 1, 2))); pi("shuflo", _mm_shufflelo_epi16(x, 0x1b)); pi("shufhi", _mm_shufflehi_epi16(x, 0xb1));
  pi("packs", _mm_packs_epi32(x, y)); pi("packus", _mm_packus_epi16(x, y)); pi("madd", _mm_madd_epi16(x, y)); pi("mulhi", _mm_mulhi_epi16(x, y)); pi("mulu", _mm_mul_epu32(x, y));
  pi("sad", _mm_sad_epu8(x, y)); pi("avg", _mm_avg_epu8(x, y)); pi("adds", _mm_adds_epi16(x, y)); pi("subs", _mm_subs_epu8(x, y)); pi("minmax", _mm_max_epi16(x, _mm_min_epu8(x, y)));
  printf("%d %d %d\n", _mm_movemask_epi8(x), _mm_extract_epi16(x, 4), _mm_cvtsi128_si32(_mm_insert_epi16(y, 99, 0)));
  unsigned csr = _mm_getcsr(); _mm_setcsr(csr | 0x8000); printf("%x\n", _mm_getcsr() & 0x8000); _mm_setcsr(csr); _mm_mfence(); _mm_pause(); _mm_stream_si128(&x, y); _mm_sfence(); pi("stream", x);
  return 0;
}
