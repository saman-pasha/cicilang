// clang++'s symbols of what mangle1 defines, each named here: one that the unit has not is no link
extern "C" int printf(const char *, ...);
void f0() asm("_Z2a1IiTnPT_XadL_Z2giEEEvv"); void f1() asm("_Z2a2IiTnRT_L_Z2giEEvv");
void f2() asm("_Z2a3ILi4ETnRAT__iL_Z2gaEEvv"); void f3() asm("_Z2a4IiTnPFT_iEXadL_Z2gfiEEEvv");
void f4() asm("_Z2a5I1ATnMT_iXadL_ZNS0_1aEEEEvv"); void f5() asm("_Z2a6IlTnPFvT_EXadL_Z2gvlEEEvv");
void f6() asm("_Z2a7IXadL_ZN1U1pEEEEvv"); void f7() asm("_Z2a7IXadL_ZN1U1qEEEEvv");
void f8() asm("_Z2a8IXadL_ZNK1A1gEvEEEvv"); void f9() asm("_Z2a9IN1n1BElTnMT_T0_XadL_ZNS1_1lEEEEvv");
void f10() asm("_Z2gfi"); void f11() asm("_Z2gvl"); void f12() asm("_Z3a10ITnDaLDn0EEvv");
void f13() asm("_Z3a10ITnDaXadL_Z2gfiEEEvv"); void f14() asm("_Z3a10ITnDaXadL_ZN1A1aEEEEvv");
void f15() asm("_Z3a10ITnDaXadL_ZN1A1fEiEEEvv"); void f16() asm("_Z3a10ITnDaXadL_ZN1A1sEEEEvv");
void f17() asm("_Z3a10ITnDaXadL_ZN1n1B1hEvEEEvv"); void f18() asm("_Z3a11ILM1Ai0EEvv");
void f19() asm("_Z3a11IXadL_ZN1A1bEEEEvv"); void f20() asm("_Z3a12ILPFvvE0EEvv");
void f21() asm("_Z3a12IXadL_ZN1A2sfEvEEEvv"); void f22() asm("_ZN1A1fEi"); void f23() asm("_ZN1A2sfEv");
void f24() asm("_ZN1n1B1hEv"); void f25() asm("_ZN2M1IXadL_ZN1A1bEEEE1mEv");
void f26() asm("_ZN2M2IXadL_ZN1A1fEiEEE1mEv"); void f27() asm("_ZNK1A1gEv");
int count() { void (*p[])() = { f0, f1, f2, f3, f4, f5, f6, f7, f8, f9, f10, f11, f12, f13, f14, f15, f16, f17, f18, f19, f20, f21, f22, f23, f24, f25, f26, f27 }; int n = 0; for (auto f : p) n += f != nullptr; return n; }
