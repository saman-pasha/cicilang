#if __has_attribute(visibility) && __has_attribute(__tls_model__) && __has_attribute(ifunc) && __has_attribute(ms_abi)
#warning a
#endif
#if __has_attribute(nodebug) && __has_attribute(no_split_stack) && __has_attribute(overloadable) && __has_attribute(regcall)
#warning b
#endif
#if __has_c_attribute(gnu::visibility) && __has_c_attribute(clang::musttail) && __has_c_attribute(__gnu__::__weakref__)
#warning c
#endif
#if __has_c_attribute(gnu::musttail) || __has_c_attribute(clang::visibility) || __has_attribute(bogus) || __has_attribute(empty_bases)
#warning d
#endif
#if __has_attribute(pcs) && __has_attribute(acquired_after) && __has_attribute(annotate)
#warning e
#endif
#ifdef __has_constexpr_builtin
#warning f
#if __has_constexpr_builtin(__builtin_fmax) && __has_constexpr_builtin(memcpy) && !__has_constexpr_builtin(__builtin_sin) && !__has_constexpr_builtin(addressof)
#warning g
#endif
#if __has_constexpr_builtin(stdc_count_ones_ui)
#warning h
#endif
#if __has_constexpr_builtin(stdc_rotate_left_ui) || __has_constexpr_builtin(bogus) || __has_constexpr_builtin(__builtin_ia32_pause)
#warning i
#endif
#endif
int x = __has_constexpr_builtin(__builtin_nan) + __has_attribute(visibility);
