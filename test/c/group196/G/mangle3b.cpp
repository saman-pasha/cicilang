// clang++'s symbols of what mangle3 defines, each named here: one that the unit has not is no link
extern "C" int printf(const char *, ...);
void f0() asm("_Z2gfi"); void f1() asm("_Z2t1I1VEvT_IiE"); void f2() asm("_Z2t2ITtTpTyE1WEvT_IJilEE");
void f3() asm("_Z2t3IXadL_Z2gfiEEEvv"); void f4() asm("_Z2t4IXadL_ZN1A1aEEEEvv");
void f5() asm("_Z2t5IXadL_ZN1A1fEiEEEvv"); void f6() asm("_Z2t6ITnDaLc99EEvv"); void f7() asm("_Z2t6ITnDaLi3EEvv");
void f8() asm("_Z2t6ITnDaXadL_Z2giEEEvv"); void f9() asm("_Z2t7IXtl1KLi4EEEEvv"); void f10() asm("_Z2t8IJEEvDpT_");
void f11() asm("_Z2t8IJidcEEvDpT_"); void f12() asm("_Z2t9IJLi1ELi2EEEvv"); void f13() asm("_Z2u1PA3_i");
void f14() asm("_Z2u2RA3_A4_i"); void f15() asm("_Z2u3PFvizE"); void f16() asm("_Z2u4M1AiMS_FiiE");
void f17() asm("_Z2u5DuDsDiw"); void f18() asm("_Z2u6PVKiPi"); void f19() asm("_Z2u7noDF16_eg");
void f20() asm("_Z2u8Dn"); void f21() asm("_Z2u9PFPFvcEiE"); void f22() asm("_Z2vvv");
void f23() asm("_Z3t10IiEDTplfp_Li1EET_"); void f24() asm("_Z3t11IiLi3EEvRAT0__T_");
void f25() asm("_Z3t12IiEvPKPKT_"); void f26() asm("_Z3t13IRA3_iEvOT_"); void f27() asm("_Z3t13IiEvOT_");
void f28() asm("_Z3t14IL1E1EEvv"); void f29() asm("_Z3t15IL1S1EEvv"); void f30() asm("_Z3t16ILb1ELc120ELln5ELj7EEvv");
void f31() asm("_Z3t17I2HTEvT_PNS1_4typeE"); void f32() asm("_Z3t18IiEvR1VIS0_IT_EES2_");
void f33() asm("_Z3t19IvJiEEvPFT_DpT0_E"); void f34() asm("_Z3t20I1AiEvMT_T0_");
void f35() asm("_Z3t21IXadL_Z2giEEEvv"); void f36() asm("_Z3t22ILDn0EEvv"); void f37() asm("_Z3u10O1ARKS_");
void f38() asm("_Z3u111VIPKcE1WI1AS_IS4_EE"); void f39() asm("_Z3u12z"); void f40() asm("_Z3u13DB7_DU9_");
void f41() asm("_Z3u14Dv4_fDv4_f"); void f42() asm("_Z3u15Cf"); void f43() asm("_Z3u16M1AKFiiRE");
void f44() asm("_Z3u172T1B1x"); void f45() asm("_Z3u18B5cxx11v"); void f46() asm("_ZN1OcoEv");
void f47() asm("_ZN1Ocv1VIT_EIiEEv"); void f48() asm("_ZN1OcvPiEv"); void f49() asm("_ZN1OixEi");
void f50() asm("_ZN1OlSEi"); void f51() asm("_ZN1OppEi"); void f52() asm("_ZN1OppEv"); void f53() asm("_ZN1OptEv");
void f54() asm("_ZN1n2v11zENS0_1ZE"); void f55() asm("_ZN3Out2In1mEv"); void f56() asm("_ZN3Out2In1sEv");
void f57() asm("_ZNK1OclEv"); void f58() asm("_ZNK1OltERKS_"); void f59() asm("_ZNK1OssERKS_");
void f60() asm("_Zli2_sPKcm"); void f61() asm("_Zli2_we");
int count() { void (*p[])() = { f0, f1, f2, f3, f4, f5, f6, f7, f8, f9, f10, f11, f12, f13, f14, f15, f16, f17, f18, f19, f20, f21, f22, f23, f24, f25, f26, f27, f28, f29, f30, f31, f32, f33, f34, f35, f36, f37, f38, f39, f40, f41, f42, f43, f44, f45, f46, f47, f48, f49, f50, f51, f52, f53, f54, f55, f56, f57, f58, f59, f60, f61 }; int n = 0; for (auto f : p) n += f != nullptr; return n; }
