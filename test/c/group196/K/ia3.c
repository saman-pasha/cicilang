/* AVX, AVX2, FMA and F16C, a function of its own target among them */
#include <stdio.h>
#include <immintrin.h>
static void pi(const char *n, __m256i v) { unsigned i[8]; _mm256_storeu_si256((__m256i *)i, v); printf("%s %x %x %x %x %x %x %x %x\n", n, i[0], i[1], i[2], i[3], i[4], i[5], i[6], i[7]); }
static void ps(const char *n, __m256 v) { float f[8]; _mm256_storeu_ps(f, v); printf("%s %g %g %g %g %g %g %g %g\n", n, f[0], f[1], f[2], f[3], f[4], f[5], f[6], f[7]); }
static void pd(const char *n, __m256d v) { double f[4]; _mm256_storeu_pd(f, v); printf("%s %g %g %g %g\n", n, f[0], f[1], f[2], f[3]); }
int main(void) {
  __m256 a = _mm256_setr_ps(1.5f, -5.5f, 9.25f, 16, 2, 3, 4, 5), b = _mm256_set1_ps(2.5f); __m256d c = _mm256_setr_pd(1, -2, 3, 4.5), d = _mm256_set1_pd(2);
  __m256i x = _mm256_setr_epi32(1, -2, 3, 0x12345678, 5, -6, 70000, 8), y = _mm256_setr_epi32(7, 6, 5, 4, 3, 2, 1, 0);
  ps("max", _mm256_max_ps(a, b)); ps("cmp", _mm256_and_ps(_mm256_cmp_ps(a, b, _CMP_GT_OQ), b)); ps("blend", _mm256_blend_ps(a, b, 0x5a)); ps("blendv", _mm256_blendv_ps(b, a, a)); ps("round", _mm256_round_ps(a, _MM_FROUND_CEIL)); ps("perm", _mm256_permute_ps(a, 0x1b)); ps("perm2", _mm256_permute2f128_ps(a, b, 0x21)); ps("hadd", _mm256_hadd_ps(a, b)); ps("rcp", _mm256_floor_ps(_mm256_sqrt_ps(b))); ps("fma", _mm256_fmadd_ps(a, b, b)); ps("fnm", _mm256_fnmsub_ps(a, b, a)); ps("cvt", _mm256_cvtepi32_ps(x)); ps("mask", _mm256_maskload_ps((float *)&a, x));
  pd("shuf", _mm256_shuffle_pd(c, d, 6)); pd("perm4", _mm256_permute4x64_pd(c, 0x4e)); pd("cmp", _mm256_and_pd(_mm256_cmp_pd(c, d, _CMP_LE_OS), c)); pd("cvt", _mm256_cvtps_pd(_mm256_extractf128_ps(a, 1))); pd("ins", _mm256_insertf128_pd(c, _mm_set_pd(8, 9), 1));
  pi("add", _mm256_add_epi32(x, y)); pi("min", _mm256_min_epi32(x, y)); pi("pshufb", _mm256_shuffle_epi8(x, y)); pi("permvar", _mm256_permutevar8x32_epi32(x, y)); pi("sllv", _mm256_sllv_epi32(x, y)); pi("srav", _mm256_srav_epi32(x, y)); pi("slli", _mm256_slli_epi16(x, 3)); pi("bytes", _mm256_slli_si256(x, 7)); pi("alignr", _mm256_alignr_epi8(x, y, 20)); pi("shuf", _mm256_shuffle_epi32(x, 0x39)); pi("perm4", _mm256_permute4x64_epi64(x, 0x1b)); pi("packs", _mm256_packs_epi32(x, y)); pi("mul", _mm256_mul_epi32(x, y)); pi("unpack", _mm256_unpackhi_epi8(x, y)); pi("cvt", _mm256_cvtepi8_epi32(_mm256_castsi256_si128(x))); pi("blend", _mm256_blend_epi32(x, y, 0xaa)); pi("sad", _mm256_sad_epu8(x, y));
  int t[16]; for (int i = 0; i < 16; i++) t[i] = i * i; pi("gather", _mm256_i32gather_epi32(t, y, 4)); pi("gmask", _mm256_mask_i32gather_epi32(x, t, y, x, 4)); pi("ph", _mm256_castsi128_si256(_mm256_cvtps_ph(a, 0))); ps("fromph", _mm256_cvtph_ps(_mm_set1_epi16(0x3e00)));
  printf("%d %d %d %x\n", _mm256_movemask_ps(a), _mm256_movemask_epi8(x), _mm256_testz_si256(x, y), _mm256_extract_epi32(x, 6)); pi("bcast", _mm256_broadcastw_epi16(_mm_cvtsi32_si128(0x1234))); _mm256_zeroupper(); return 0;
}
