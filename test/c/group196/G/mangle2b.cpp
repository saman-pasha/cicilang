// clang++'s symbols of what mangle2 defines, each named here: one that the unit has not is no link
extern "C" int printf(const char *, ...);
void f0() asm("_Z2b1I1ViEvT_IT0_EPS1_IiE"); void f1() asm("_Z2b2ITtTyTpTyE2PkEvT_IiJlcEE");
void f2() asm("_Z2b3I2PkJilcEEvT_IJDpT0_EE"); void f3() asm("_Z2b3ITtTpTyE1WJiiEEvT_IJDpT0_EE");
void f4() asm("_Z2b4I1VIlEEvNT_4typeEPNS2_2In2itES3_"); void f5() asm("_Z2b5IiEvN1VIT_E4typeES0_IS0_IS2_EE");
void f6() asm("_Z2b6IXtl1KEEEvv"); void f7() asm("_Z2b6IXtl1KLi0ELi2EtlA4_cLc97ELc0ELc98EEEEEvv");
void f8() asm("_Z2b6IXtl1KLi1EEEEvv"); void f9() asm("_Z2b7IXtl2K2tl1KELi3EEEEiv");
void f10() asm("_Z2b7IXtl2K2tl1KLi1EEEEEiv"); void f11() asm("_Z2b8IXtl2K3L1E1ELb1ELh7ELln5EEEEvv");
void f12() asm("_Z2b9ILMN1n1QEi0EEiv"); void f13() asm("_Z2b9IXadL_ZN1n1Q1aEEEEiv"); void f14() asm("_Z2tgB1aB1ci");
void f15() asm("_Z2tzB1zv"); void f16() asm("_Z3b10IN1n1QETnMT_Fv1VIiEEXadL_ZNS1_1fES4_EEEvPS2_");
void f17() asm("_Z3b11IXcvRKiL_ZN1n1Q1sEEEiEiT0_"); void f18() asm("_Z3b11IXcvRKiL_ZN1n2obEEENS2_1QEEiT0_");
void f19() asm("_Z3b12IXadL_ZN1n2fnENS0_1QEEEEvS1_"); void f20() asm("_Z3b13I1VEvv");
void f21() asm("_Z3b13IN1n2NVEEvv"); void f22() asm("_ZN1n1Q1fE1VIiE"); void f23() asm("_ZN1n2tnB2v2Ev");
void f24() asm("_ZN4HoldI1VE1mEv"); void f25() asm("_ZN4HoldIN1n2NVEE1mEv");
int count() { void (*p[])() = { f0, f1, f2, f3, f4, f5, f6, f7, f8, f9, f10, f11, f12, f13, f14, f15, f16, f17, f18, f19, f20, f21, f22, f23, f24, f25 }; int n = 0; for (auto f : p) n += f != nullptr; return n; }
