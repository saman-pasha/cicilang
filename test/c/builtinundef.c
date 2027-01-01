/* A NAME OF A BUILTIN MACRO'S SHAPE THAT A LIBRARY HEADER'S TABLE OR THE COMMAND LINE DEFINED IS NO BUILTIN MACRO, for the
   driver gate (1.6.166; built as C and as C++ under -D__STDC_CMD__=1): clang warns of a macro of its builtin file alone */
#include <lk_stdc.h>
#undef __STDC_WANT_LIB_EXT1__
#undef __STDC_LK__
#undef __cpp_lib_lk
#undef __STDC_CMD__
#undef __STDC_NOT_DEFINED__
#define __STDC_NEW__ 1
#undef __STDC_NEW__
#undef __STDC_HOSTED__
#undef __STDC_UTF_16__
#define __STDC__ 2
#ifdef __cplusplus
#undef __cpp_rtti
#define __cpp_exceptions 1
#undef __STDCPP_THREADS__
#undef __cplusplus
#else
#undef __STDC_VERSION__
#endif
#undef __LINE__
int main(void) { return 0; }
