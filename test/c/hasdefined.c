/* The feature tests that are macros in each language, a line a name, for the driver gate (1.6.166): __has_cpp_attribute is
   C++'s and __has_c_attribute C's, as clang registers them; read by -E -P as C and as C++ */
#ifdef __has_cpp_attribute
has_cpp_attribute yes
#else
has_cpp_attribute no
#endif
#ifdef __has_c_attribute
has_c_attribute yes
#else
has_c_attribute no
#endif
#ifdef __has_attribute
has_attribute yes
#else
has_attribute no
#endif
#ifdef __has_feature
has_feature yes
#else
has_feature no
#endif
#ifdef __has_extension
has_extension yes
#else
has_extension no
#endif
#ifdef __has_builtin
has_builtin yes
#else
has_builtin no
#endif
#ifdef __has_include
has_include yes
#else
has_include no
#endif
#ifdef __has_include_next
has_include_next yes
#else
has_include_next no
#endif
#ifdef __has_embed
has_embed yes
#else
has_embed no
#endif
#ifdef __has_declspec_attribute
has_declspec_attribute yes
#else
has_declspec_attribute no
#endif
#ifdef __has_warning
has_warning yes
#else
has_warning no
#endif
#ifdef __is_identifier
is_identifier yes
#else
is_identifier no
#endif
#ifdef __is_target_arch
is_target_arch yes
#else
is_target_arch no
#endif
#ifdef __is_target_os
is_target_os yes
#else
is_target_os no
#endif
#ifdef __is_target_vendor
is_target_vendor yes
#else
is_target_vendor no
#endif
#ifdef __is_target_environment
is_target_environment yes
#else
is_target_environment no
#endif
#ifdef __is_target_variant_os
is_target_variant_os yes
#else
is_target_variant_os no
#endif
#ifdef __is_target_variant_environment
is_target_variant_environment yes
#else
is_target_variant_environment no
#endif
#ifdef __building_module
building_module yes
#else
building_module no
#endif
