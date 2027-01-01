/* __has_cpp_attribute in C is no macro, for the driver gate (1.6.166): the header's own definition of it stands */
#ifndef __has_cpp_attribute
#define __has_cpp_attribute(x) 0
#endif
#if __has_cpp_attribute(clang::fallthrough)
int c;
#else
int d;
#endif
#if __is_target_variant_os(ios) || __is_target_variant_environment(macabi)
int e;
#else
int f;
#endif
int g = __has_cpp_attribute(nodiscard);
int main(void) { return g + d + f; }
