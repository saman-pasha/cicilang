/* the attributes of a function's versions, and aarch64's macro of them (1.6.214) */
int a[] = { __has_attribute(target), __has_attribute(target_clones), __has_attribute(target_version), __has_attribute(ifunc) };
_Static_assert(__has_attribute(target) && __has_attribute(target_clones), "both");
#ifdef __HAVE_FUNCTION_MULTI_VERSIONING
#warning there
#endif
#if __has_attribute(target_version)
#warning target_version
#endif
#define __HAVE_FUNCTION_MULTI_VERSIONING 2
#define __CHAR_BIT__ 9
__attribute__((target_version("sve"))) int only(void) { return 1; }
