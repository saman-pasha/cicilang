#include <cmath>
#if __has_attribute(visibility) && __has_attribute(__tls_model__) && __has_cpp_attribute(clang::no_destroy) && __has_cpp_attribute(gnu::ifunc) && __has_cpp_attribute(_Clang::__always_destroy__)
#warning a
#endif
#if __has_cpp_attribute(gnu::init_priority) && __has_attribute(internal_linkage) && __has_cpp_attribute(clang::internal_linkage)
#warning b
#endif
#if __has_cpp_attribute(gnu::musttail) || __has_cpp_attribute(clang::visibility) || __has_cpp_attribute(bogus::cold)
#warning c
#endif
#ifdef __has_constexpr_builtin
#if __has_constexpr_builtin(addressof) && __has_constexpr_builtin(forward) && __has_constexpr_builtin(__builtin_strlen) && !__has_constexpr_builtin(stdc_count_ones_ui) && __has_constexpr_builtin(__builtin_is_constant_evaluated)
#warning d
#endif
#endif
int main() { return std::fmax(1.0, 2.0) == 2.0 ? 0 : 1; }
