extern "C" int printf(const char *, ...);
namespace a_1 { struct S_1 {}; } namespace d_1 { int h_1(const a_1::S_1 &) { return 8; } int k_1(const a_1::S_1 &, int) { return 9; } } namespace a_1 { using d_1::h_1; using d_1::k_1; int k_1(const S_1 &) { return 7; } }
namespace z_1 { int k_1(int) { return 1; } int r_1() { a_1::S_1 s_1; return h_1(s_1) * 100 + k_1(s_1, 1) * 10 + k_1(s_1); } }
int main_1() { a_1::S_1 s_1; printf("%d %d %d %d\n", h_1(s_1), k_1(s_1), k_1(s_1, 2), z_1::r_1()); return 0; }
namespace a_2 { struct S_2 {}; } namespace d_2 { int f_2(const a_2::S_2 &) { return 1; } int f_2(double) { return 2; } }
namespace a_2 { namespace b_2 { using ::d_2::f_2; int g1_2() { S_2 s_2; return f_2(s_2); } } }
namespace a_2 { using ::a_2::b_2::f_2; int g2_2() { S_2 s_2; return f_2(s_2) * 10 + d_2::f_2(1.5); } }
namespace d_2 { using ::a_2::f_2; int g3_2() { a_2::S_2 s_2; return f_2(s_2) * 10 + f_2(2.5); } }
using namespace a_2::b_2;
int main_2() { a_2::S_2 s_2; printf("%d %d %d %d %d\n", a_2::b_2::g1_2(), a_2::g2_2(), d_2::g3_2(), a_2::f_2(s_2), f_2(1)); return 0; }
namespace a_3 { namespace b_3 { namespace e_3 { struct X_3 {}; } } } struct G_3 : a_3::b_3::e_3::X_3 {};  G_3 g_3;
namespace a_3 { namespace b_3 { namespace e_3 { int h_3(const X_3 &) { return 6; } } } }
namespace d_3 { template <class Q_3> auto tr1_3(const Q_3 &x_3, int) -> decltype(h_3(x_3)) { return h_3(x_3); } template <class Q_3> int tr1_3(const Q_3 &, ...) { return -1; } template <class Q_3> int tr2_3(const Q_3 &x_3) { return h_3(x_3); } }
using ::a_3::b_3::e_3::h_3;
int main_3() { printf("%d ", d_3::tr1_3(g_3, 0)); printf("%d ", d_3::tr2_3(g_3)); printf("%d\n", h_3(g_3)); return 0; }
namespace a_4 { struct S_4 {}; int h_4(const S_4 &) { return 6; } } struct G_4 {};  G_4 g_4; namespace z_4 { int h_4(const G_4 &) { return 7; } int h_4(int) { return 8; } }
namespace d_4 { template <class Q_4> auto tr1_4(const Q_4 &x_4, int) -> decltype(h_4(x_4)) { return h_4(x_4); } template <class Q_4> int tr1_4(const Q_4 &, ...) { return -1; } template <class Q_4> int tr2_4(const Q_4 &x_4) { return h_4(x_4); } }
using ::z_4::h_4;
int main_4() { printf("%d ", d_4::tr1_4(g_4, 0)); printf("%d ", d_4::tr2_4(g_4)); printf("%d\n", h_4(g_4)); return 0; }
namespace a_5 { struct S_5 {}; } struct G_5 : a_5::S_5 {}; namespace { template <class Q_5> int h_5(Q_5) { return 3; } int k_5(a_5::S_5) { return 4; } }
template <class Q_5> auto tr5_5(const Q_5 &x_5, int) -> decltype(h_5(x_5)) { return h_5(x_5); } template <class Q_5> int tr5_5(const Q_5 &, ...) { return -1; } template <class Q_5> auto tr6_5(const Q_5 &x_5, int) -> decltype(k_5(x_5)) { return k_5(x_5); } template <class Q_5> int tr7_5(const Q_5 &x_5) { return h_5(x_5) + k_5(x_5); }
namespace a_5 { namespace { template <class Q_5> int h_5(const Q_5 &) { return 14; } int k_5(const S_5 &) { return 15; } } }
int main_5() { G_5 g_5; printf("%d %d %d %d\n", tr5_5(g_5, 0), tr6_5(g_5, 0), tr7_5(g_5), h_5(g_5)); return 0; }
namespace a_6 { struct S_6 {}; } struct G_6 : a_6::S_6 {}; namespace { template <class Q_6> int h_6(Q_6) { return 3; } int k_6(a_6::S_6) { return 4; } }
template <class Q_6> auto tr5_6(const Q_6 &x_6, int) -> decltype(h_6(x_6)) { return h_6(x_6); } template <class Q_6> int tr5_6(const Q_6 &, ...) { return -1; } template <class Q_6> auto tr6_6(const Q_6 &x_6, int) -> decltype(k_6(x_6)) { return k_6(x_6); } template <class Q_6> int tr7_6(const Q_6 &x_6) { return h_6(x_6) + k_6(x_6); }
int main_6() { G_6 g_6; printf("%d %d %d %d\n", tr5_6(g_6, 0), tr6_6(g_6, 0), tr7_6(g_6), h_6(g_6)); return 0; }
template <class T_7> struct Wg_7 { T_7 t_7; }; namespace a_7 { struct S_7 {}; int f_7(const S_7 &) { return 4; } } namespace a_7 { namespace b_7 { struct T_7 : a_7::S_7 { friend int f_7(const T_7 &, int) { return 1; } }; } }
namespace a_7 { template <class Q_7> int f_7(const Q_7 &) { return 13; } }
namespace a_7 { namespace b_7 { namespace e_7 { int r1_7() { return (f_7)(::Wg_7<a_7::b_7::T_7>()); } int r2_7() { return ::a_7::f_7(::Wg_7<a_7::b_7::T_7>()); } int r3_7() { return f_7(::Wg_7<a_7::b_7::T_7>()); } int r4_7() { return (f_7)(a_7::S_7()); } int r5_7() { return (f_7)(3); } } } }
int main_7() { printf("%d %d %d %d %d\n", a_7::b_7::e_7::r1_7(), a_7::b_7::e_7::r2_7(), a_7::b_7::e_7::r3_7(), a_7::b_7::e_7::r4_7(), a_7::b_7::e_7::r5_7()); return 0; }
template <class T_8> struct Wg_8 { T_8 t_8; }; namespace a_8 { struct S_8 {}; int f_8(const S_8 &) { return 4; } } namespace d_8 { int f_8(const a_8::S_8 &, int = 0) { return 20; } }
namespace a_8 { template <class Q_8> int f_8(const Q_8 &) { return 13; } int r1_8() { return (f_8)(::Wg_8<int>()); } int r2_8() { return ::a_8::f_8(::Wg_8<int>()); } int r3_8() { return f_8(::Wg_8<int>()); } int r4_8() { return f_8(S_8()); } }
namespace a_8 { using ::d_8::f_8; int r5_8() { return f_8(S_8(), 1); } } 
int main_8() { printf("%d %d %d %d %d\n", a_8::r1_8(), a_8::r2_8(), a_8::r3_8(), a_8::r4_8(), a_8::r5_8()); return 0; }
namespace a_9 { struct S_9 {}; int f_9(...) { return 1; } template <class T_9> int g_9(const T_9 &) { return 2; } } namespace b_9 { struct D_9 : a_9::S_9 {}; template <class T_9> struct W_9 { T_9 t_9; }; template <class T_9, int N_9> struct V_9 { T_9 t_9[N_9]; }; } template <class T_9> struct H_9 { T_9 t_9; }; template <template <class> class TT_9> struct TH_9 { };
int main_9() { printf("%d %d %d %d %d\n", f_9(b_9::W_9<b_9::D_9>()), f_9(b_9::W_9<a_9::S_9 *>()), g_9(H_9<H_9<a_9::S_9>>()), g_9(b_9::V_9<H_9<b_9::D_9>, 2>()), g_9(H_9<int (*)(a_9::S_9)>())); printf("%d\n", f_9(H_9<const b_9::D_9[2]>())); return 0; }
int main() { printf("1: "); printf("= %d\n", main_1()); printf("2: "); printf("= %d\n", main_2()); printf("3: "); printf("= %d\n", main_3()); printf("4: "); printf("= %d\n", main_4()); printf("5: "); printf("= %d\n", main_5()); printf("6: "); printf("= %d\n", main_6()); printf("7: "); printf("= %d\n", main_7()); printf("8: "); printf("= %d\n", main_8()); printf("9: "); printf("= %d\n", main_9()); return 0; }
