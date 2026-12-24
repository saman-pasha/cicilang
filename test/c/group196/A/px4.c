#pragma STDC FP_CONTRACT ON
#pragma STDC FENV_ACCESS off
#pragma STDC
#pragma STDC FENV_ROUND FE_X
#pragma STDC CX_LIMITED_RANGE MAYBE
#pragma STDC FENV_ACCESS
#pragma STDC NOTHING ON
#pragma push_macro("A") x
#pragma push_macro("A" "B")
#pragma push_macro(A)
#pragma push_macro "A"
#pragma push_macro("")
#pragma pop_macro("A")
#pragma pop_macro("A")
#pragma pop_macro
int c0; _Pragma() int c1;
_Pragma(3) int c2;
_Pragma
int c3;
#define printf 2
#pragma GCC poison printf
#pragma GCC poison zz yy
#define zz 1
#undef yy
#ifdef zz
#endif
#if yy
#endif
#pragma GCC poison 3
int x = zz + yy;
int y = printf + u1;
