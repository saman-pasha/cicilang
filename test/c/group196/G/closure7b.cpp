// clang++'s symbols of what closure7 defines, each named here: one that the unit has not is no link
extern "C" int printf(const char *, ...);
void f0() asm("_Z2cxi"); void f1() asm("_Z2dfi"); void f2() asm("_Z2tvIlET_v"); void f3() asm("_Z3extv");
void f4() asm("_Z3genv"); void f5() asm("_Z3idfi"); void f6() asm("_Z3inbv"); void f7() asm("_Z3inlv");
void f8() asm("_Z4callIN1S1bMUlvE_EEiT_"); void f9() asm("_Z4callIZ3inbvEUlvE_EiT_");
void f10() asm("_Z4callIZN1T2tmEvEUlvE_EiT_"); void f11() asm("_Z4callIZN1n1fEvEUlvE_EiT_");
void f12() asm("_ZN1S1mEi"); void f13() asm("_ZN1S1oEi"); void f14() asm("_ZN1T2tmEv"); void f15() asm("_ZN1n1fEv");
void f16() asm("_ZN3BoxIZ3inbvE3LocE3getEv"); void f17() asm("_ZNK1S1aMUlvE_clEv");
void f18() asm("_ZNK1S1bMUlvE_clEv"); void f19() asm("_ZNK2Ag1aMUlvE_clEv"); void f20() asm("_ZNK3lamMUliE_clEi");
void f21() asm("_ZZ2cxiENKUliE_clEi"); void f22() asm("_ZZ2tvIlET_vENKUllE_clEl");
void f23() asm("_ZZ3inbvEN3Loc1vEv"); void f24() asm("_ZZ3inbvENKUlvE_clEv"); void f25() asm("_ZZ3inlvENKUlvE_clEv");
void f26() asm("_ZZN1S1mEiEd_NKUlvE_clEv"); void f27() asm("_ZZN1T2tmEvENKUlvE_clEv");
void f28() asm("_ZZN1n1fEvENKUlvE_clEv"); void f29() asm("_ZZZ3inlvENKUlvE_clEvEN1L1gEv");
int count() { void (*p[])() = { f0, f1, f2, f3, f4, f5, f6, f7, f8, f9, f10, f11, f12, f13, f14, f15, f16, f17, f18, f19, f20, f21, f22, f23, f24, f25, f26, f27, f28, f29 }; int n = 0; for (auto f : p) n += f != nullptr; return n; }
