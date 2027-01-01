#include <stdio.h>
#define S(x) #x
#define V(x) S(x)
#define P(m) if (V(m)[0] != #m[0] || sizeof V(m) != sizeof #m) printf(#m " %s\n", V(m))
#define __EXCEPTIONS__ __EXCEPTIONS
int main(void) {
  P(__PIC__); P(__pic__); P(__PIE__); P(__pie__); P(__FAST_MATH__); P(__FINITE_MATH_ONLY__); P(__NO_MATH_ERRNO__); P(__STDC_HOSTED__); P(_REENTRANT); P(__EXCEPTIONS); P(__SSP__); P(__SSP_STRONG__); P(__SSP_ALL__);
  P(__CET__); P(__NO_INLINE__); P(__OPTIMIZE__); P(__GNUC_STDC_INLINE__); P(__GNUC_GNU_INLINE__); P(__CHAR_UNSIGNED__); P(__WCHAR_TYPE__); P(__WCHAR_MAX__); P(__WCHAR_MIN__); P(__SIZEOF_WCHAR_T__); P(__LDBL_DIG__);
  P(__SIZEOF_LONG_DOUBLE__); P(__code_model_small__); P(__code_model_medium__); P(__GCC_ATOMIC_CHAR8_T_LOCK_FREE); P(__GCC_HAVE_DWARF2_CFI_ASM); P(__clang_wide_literal_encoding__);
#ifdef __EXCEPTIONS
  printf("eh\n");
#endif
  return 0; }
