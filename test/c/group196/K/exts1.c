#ifdef __ARM_FEATURE_SVE2
#warning SVE2
#endif
#ifdef __ARM_FEATURE_SVE
#warning SVE
#endif
#ifdef __ARM_FEATURE_SME2
#warning SME2
#endif
#ifdef __ARM_FEATURE_AES
#warning AES
#endif
#ifdef __ARM_FEATURE_CRYPTO
#warning CRYPTO
#endif
#ifdef __ARM_FEATURE_SHA3
#warning SHA3
#endif
#ifdef __ARM_FEATURE_SVE_BF16
#warning SVE_BF16
#endif
#ifdef __ARM_FP
#warning FP
#endif
#ifdef __ARM_NEON
#warning NEON
#endif
#ifdef __XSAVE__
#warning XSAVE
#endif
#ifdef __POPCNT__
#warning POPCNT
#endif
#ifdef __CRC32__
#warning CRC32
#endif
#ifdef __AVX__
#warning AVX
#endif
#ifdef __SSE4_1__
#warning SSE4.1
#endif
int main(void) { return 0; }
