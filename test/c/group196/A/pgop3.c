char *strcpy(char *, const char *);
_Pragma("pop_macro(\"X\")") _Pragma("push_macro(\"\")")
_Pragma("STDC FP_CONTRACT MAYBE") _Pragma("STDC NOPE ON")
#define SR _Pragma("STDC FENV_ROUND FE_NO")
SR
_Pragma("GCC error \"no\"")
_Pragma("GCC diagnostic nope") _Pragma("GCC diagnostic pop") _Pragma("clang diagnostic ignored \"-Wnosuch\"") _Pragma("clang diagnostic ignored foo")
_Pragma("weak") _Pragma("weak a =") _Pragma("pack(3)") _Pragma("ms_struct x") _Pragma("once")
_Pragma("GCC poison strcpy")
_Pragma("clang attribute pop")
int main(void) { char a[4]; strcpy(a, "b"); int i; _Pragma("unroll") i = 0; return i; }
