/* Apple's <stdio.h> and <secure/_stdio.h>, their form (1.6.170): sprintf and vsprintf are deprecated by a macro of <sys/cdefs.h>;
   in C they are macros over the _chk builtins too, in C++ they are the functions */
#ifndef LK_MACSTDIO_H
#define LK_MACSTDIO_H
#include <lk_maccdefs.h>
#ifdef __cplusplus
extern "C" {
#endif
typedef __builtin_va_list lk_mva_list;
int printf(const char * __restrict, ...) __lk_mprintflike(1, 2);
int snprintf(char * __restrict, __SIZE_TYPE__, const char * __restrict, ...) __lk_mprintflike(3, 4);
#if !defined(_POSIX_C_SOURCE)
__lk_mdeprecated_msg("This function is provided for compatibility reasons only.  Due to security concerns inherent in the design of sprintf(3), it is highly recommended that you use snprintf(3) instead.")
#endif
int	 sprintf(char * __restrict, const char * __restrict, ...) __lk_mprintflike(2, 3);
#if !defined(_POSIX_C_SOURCE)
__lk_mdeprecated_msg("This function is provided for compatibility reasons only.  Due to security concerns inherent in the design of vsprintf(3), it is highly recommended that you use vsnprintf(3) instead.")
#endif
int	 vsprintf(char * __restrict, const char * __restrict, lk_mva_list) __lk_mprintflike(2, 0);
#ifdef __cplusplus
}
#else
#undef sprintf
#define sprintf(str, ...) \
  __builtin___sprintf_chk (str, 0, __builtin_object_size (str, 1), __VA_ARGS__)
#undef vsprintf
#define vsprintf(str, format, ap) \
  __builtin___vsprintf_chk (str, 0, __builtin_object_size (str, 1), format, ap)
#endif
#endif
