/* SSE3 to SSE4.2, AES, PCLMUL, POPCNT, LZCNT, BMI, RDRAND's kin that a program names */
#include <stdio.h>
#include <x86intrin.h>
static void pi(const char *n, __m128i v) { unsigned i[4]; _mm_storeu_si128((__m128i *)i, v); printf("%s %x %x %x %x\n", n, i[0], i[1], i[2], i[3]); }
static void ps(const char *n, __m128 v) { float f[4]; _mm_storeu_ps(f, v); printf("%s %g %g %g %g\n", n, f[0], f[1], f[2], f[3]); }
int main(void) {
  __m128i x = _mm_setr_epi32(0x01020304, -2, 0x12345678, 4000000), y = _mm_setr_epi32(7, 3, -9, 70000); __m128 a = _mm_setr_ps(1.5f, -5.5f, 9.25f, 16), b = _mm_setr_ps(4, 4, 2, 0.5f);
  ps("hadd", _mm_hadd_ps(a, b)); ps("addsub", _mm_addsub_ps(a, b)); ps("dup", _mm_moveldup_ps(a)); ps("floor", _mm_floor_ps(a)); ps("round", _mm_round_ps(a, _MM_FROUND_TO_NEAREST_INT | _MM_FROUND_NO_EXC)); ps("blend", _mm_blend_ps(a, b, 5)); ps("dp", _mm_dp_ps(a, b, 0x71)); ps("ins", _mm_insert_ps(a, b, 0x5c));
  pi("pshufb", _mm_shuffle_epi8(x, _mm_setr_epi8(3, 2, 1, 0, 15, -1, 14, 13, 7, 6, 5, 4, 0, 0, 1, 1))); pi("alignr", _mm_alignr_epi8(x, y, 5)); pi("hadd", _mm_hadd_epi32(x, y)); pi("abs", _mm_abs_epi16(y)); pi("sign", _mm_sign_epi32(x, y)); pi("maddubs", _mm_maddubs_epi16(x, y));
  pi("min", _mm_min_epi32(x, y)); pi("maxu", _mm_max_epu32(x, y)); pi("mullo", _mm_mullo_epi32(x, y)); pi("cvt", _mm_cvtepi8_epi32(x)); pi("cvtu", _mm_cvtepu16_epi32(x)); pi("blendv", _mm_blendv_epi8(x, y, y)); pi("blend", _mm_blend_epi16(x, y, 0xa5)); pi("cmpgt", _mm_cmpgt_epi64(x, y)); pi("mpsadbw", _mm_mpsadbw_epu8(x, y, 5));
  printf("%d %d %d %x %lld\n", _mm_testz_si128(x, y), _mm_testc_si128(x, x), _mm_test_all_zeros(x, y), _mm_extract_epi32(x, 2), _mm_extract_epi64(x, 1)); pi("insert", _mm_insert_epi8(x, 0x7f, 9)); pi("minpos", _mm_minpos_epu16(x));
  printf("%x %x %llx\n", _mm_crc32_u8(1, 2), _mm_crc32_u32(7, 0xdeadbeef), _mm_crc32_u64(7, 123456789)); __m128i s = _mm_loadu_si128((const __m128i *)"hello, wide word"), w = _mm_setr_epi8(' ', ',', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
  printf("%d %d\n", _mm_cmpistri(w, s, _SIDD_CMP_EQUAL_ANY), _mm_cmpistrc(w, s, _SIDD_CMP_EQUAL_ANY)); pi("strm", _mm_cmpistrm(w, s, _SIDD_CMP_EQUAL_ANY | _SIDD_UNIT_MASK));
  pi("aesenc", _mm_aesenc_si128(x, y)); pi("aesdeclast", _mm_aesdeclast_si128(x, y)); pi("keygen", _mm_aeskeygenassist_si128(x, 0x1b)); pi("clmul", _mm_clmulepi64_si128(x, y, 0x10));
  printf("%d %lld %u %llu %u %u %llx %x %x\n", _mm_popcnt_u32(0xff), (long long)_mm_popcnt_u64(-1), _lzcnt_u32(8), _tzcnt_u64(64), _blsr_u32(12), _andn_u32(12, 7), _pdep_u64(0x5a, 0x0f0f0f), _pext_u32(0x12345678, 0xff00ff), _bextr_u32(0x12345678, 8, 12));
  printf("%d %x %u\n", __bsrd(16), __bswapd(0x01020304), _rotl(0x80000001u, 4)); unsigned aux; printf("%d\n", __rdtsc() != 0 && __rdtscp(&aux) != 0);
  return 0;
}
