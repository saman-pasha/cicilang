#include <stdint.h>
#include <limits.h>
#if __has_include(<unwind.h>) && __has_include(<cpuid.h>) && !__has_include(<nosuch_unwind.h>)
#include <cpuid.h>
#endif
int32_t a = INT_MAX; unsigned long b = __UINTPTR_MAX__;
int leaf(void) { return __get_cpuid_max(0, 0) > 0; }
