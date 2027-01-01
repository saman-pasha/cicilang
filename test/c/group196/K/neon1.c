/* NEON's intrinsics, clang's own <arm_neon.h> over its builtins */
#include <arm_neon.h>
#include <stdio.h>
static void p32(const char *n, int32x4_t v) { int i[4]; vst1q_s32(i, v); printf("%s %d %d %d %d\n", n, i[0], i[1], i[2], i[3]); }
static void pf(const char *n, float32x4_t v) { float f[4]; vst1q_f32(f, v); printf("%s %g %g %g %g\n", n, f[0], f[1], f[2], f[3]); }
static void p8(const char *n, uint8x16_t v) { unsigned char b[16]; vst1q_u8(b, v); printf("%s", n); for (int i = 0; i < 16; i++) printf(" %d", b[i]); printf("\n"); }
int main(void) {
  int32_t ai[4] = {1, -2, 300000, 4}, bi[4] = {5, 6, -7, 80000}; int32x4_t a = vld1q_s32(ai), b = vld1q_s32(bi);
  float af[4] = {1.5f, -2.5f, 9, 16}; float32x4_t x = vld1q_f32(af), y = vdupq_n_f32(2);
  p32("add", vaddq_s32(a, b)); p32("max", vmaxq_s32(a, b)); p32("min", vminq_s32(a, b)); p32("mla", vmlaq_s32(a, b, b)); p32("shl", vshlq_n_s32(a, 3)); p32("shr", vshrq_n_s32(a, 1)); p32("sra", vsraq_n_s32(a, b, 2)); p32("abs", vabsq_s32(a)); p32("qadd", vqaddq_s32(a, vdupq_n_s32(2147483647))); p32("mull", vreinterpretq_s32_s64(vmull_s32(vget_low_s32(a), vget_high_s32(b)))); p32("cgt", vreinterpretq_s32_u32(vcgtq_s32(a, b))); p32("bsl", vbslq_s32(vcgtq_s32(a, b), a, b)); p32("padd", vpaddq_s32(a, b)); p32("rev", vrev64q_s32(a)); p32("ext", vextq_s32(a, b, 3)); p32("zip", vzip1q_s32(a, b)); p32("trn", vtrnq_s32(a, b).val[1]); p32("lane", vsetq_lane_s32(77, a, 2)); p32("dupl", vdupq_laneq_s32(b, 3)); p32("qdmulh", vqdmulhq_s32(a, b));
  pf("mul", vmulq_f32(x, y)); pf("fma", vfmaq_f32(x, y, y)); pf("sqrt", vsqrtq_f32(vabsq_f32(x))); pf("rnd", vrndnq_f32(x)); pf("cvt", vcvtq_f32_s32(a)); p32("cvti", vcvtq_s32_f32(x)); pf("max", vmaxnmq_f32(x, y)); pf("recpe", vrndq_f32(vmulq_n_f32(vrecpeq_f32(y), 16))); pf("div", vdivq_f32(x, y)); pf("lanef", vmulq_laneq_f32(x, x, 3)); pf("fmal", vfmaq_laneq_f32(x, y, x, 2));
  printf("%d %d %g %g %d %lld\n", vaddvq_s32(a), vmaxvq_s32(b), vaddvq_f32(x), vmaxvq_f32(x), vgetq_lane_s32(a, 1), (long long)vaddlvq_s32(a));
  uint8_t t[32]; for (int i = 0; i < 32; i++) t[i] = i * 7; uint8x16_t u = vld1q_u8(t), w = vld1q_u8(t + 16); p8("tbl", vqtbl1q_u8(u, vandq_u8(w, vdupq_n_u8(15)))); p8("avg", vrhaddq_u8(u, w)); p8("cnt", vcntq_u8(u)); p8("clz", vclzq_u8(u)); p8("narrow", vcombine_u8(vmovn_u16(vmovl_u8(vget_low_u8(u))), vqmovn_u16(vaddl_u8(vget_high_u8(u), vget_high_u8(w))))); p8("abd", vabdq_u8(u, w)); p8("shl", vshlq_u8(u, vdupq_n_s8(-2)));
  uint8x16x2_t l2 = vld2q_u8(t); p8("ld2", l2.val[0]); p8("ld2b", l2.val[1]); uint8x8x3_t l3 = vld3_u8(t); p8("ld3", vcombine_u8(l3.val[1], l3.val[2])); uint8_t o[32]; vst2q_u8(o, l2); printf("%d %d %d\n", o[0], o[1], o[31]); float32x4x4_t f4; f4.val[0] = x; f4.val[1] = y; f4.val[2] = x; f4.val[3] = y; float o4[16]; vst4q_f32(o4, f4); printf("%g %g %g\n", o4[0], o4[1], o4[4]); p32("ld1l", vld1q_lane_s32(bi, a, 1)); p32("ld1d", vld1q_dup_s32(bi + 3));
  return 0;
}
