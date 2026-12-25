// What stands in the scope of a namespace or a class, or hides one, and is taken (1.6.214).
namespace n_1 { struct Q_1 { int k_1; }; int g_1(Q_1 a_1) { return a_1.k_1; } int Z_1 = 3; Q_1 K_1(); }
n_1::Q_1 n_1::K_1() { Q_1 q_1; q_1.k_1 = Z_1; return q_1; }
int main() { n_1::Q_1 a_1 = n_1::K_1(); return g_1(a_1); }
namespace n_2 { struct Q_2 { int k_2; static int s_2; int m_2(Q_2); struct I_2 { int w_2; }; I_2 f_2(); }; int Z_2 = 3; typedef int T_2; }
int n_2::Q_2::s_2 = Z_2;
int n_2::Q_2::m_2(Q_2 a_2) { T_2 t_2 = Z_2; I_2 i_2; i_2.w_2 = t_2; return a_2.k_2 + i_2.w_2; }
n_2::Q_2::I_2 n_2::Q_2::f_2() { I_2 x_2; x_2.w_2 = Z_2; return x_2; }
namespace n_3 { struct S_3; typedef int T_3; int Z_3; }
struct n_3::S_3 { T_3 a_3; int f_3() { return Z_3; } };
int h_3(n_3::S_3 *p_3) { return p_3->f_3(); }
namespace n_4 { typedef int T_4; int Z_4; }
int h_4(int Z_4) { typedef long T_4; T_4 a_4 = Z_4; return a_4; }
struct T1_4 { typedef char T_4; T_4 b_4; int Z_4; int f_4() { return Z_4 + b_4; } };
namespace n_5 { typedef int T_5; int Z_5; }
template <class T_5> T_5 h_5(T_5 a_5) { T_5 b_5 = a_5; return b_5; }
template <int Z_5> int k_5() { return Z_5; }
int m_5 = h_5(3) + k_5<4>();
namespace n_6 { typedef int T_6; int Z_6; }
typedef long T_6; int Z_6 = 4;
T_6 x_6 = Z_6;
namespace n_7 { struct B_7 { typedef int T_7; int Z_7; int g_7(); }; typedef char T_7; int Z_7; int g_7(); }
struct D_7 : n_7::B_7 { T_7 a_7; int f_7() { return Z_7 + g_7(); } };
namespace n_8 { namespace m_8 { typedef int T_8; int Z_8; } using namespace m_8; T_8 a_8 = Z_8; }
n_8::T_8 b_8 = n_8::Z_8;
namespace n_9 { namespace m_9 { typedef int T_9; int Z_9; } }
namespace n_9 { using m_9::T_9; T_9 a_9; }
n_9::T_9 b_9;
namespace n_10 { typedef int T_10; int Z_10; }
namespace A_10 = n_10;
int f_10() { using namespace A_10; T_10 a_10 = Z_10; return a_10; }
namespace n_11 { typedef int T_11; int Z_11; }
int f_11() { using n_11::Z_11; return Z_11; }
int g_11() { n_11::T_11 a_11 = 3; return a_11; }
namespace n_12 { typedef int T_12; int Z_12(T_12); int Y_12(T_12, int = 3); }
int n_12::Z_12(T_12 a_12) { return a_12 + Y_12(a_12); }
int n_12::Y_12(T_12 a_12, int b_12) { return a_12 + b_12; }
namespace n_13 { enum E_13 { A1_13, A2_13 }; enum class F_13 { B1_13 }; int Z_13(E_13); }
int n_13::Z_13(E_13 e_13) { return e_13 == A1_13 ? 1 : A2_13; }
int k_13() { n_13::E_13 e_13 = n_13::A1_13; return Z_13(e_13); }
namespace n_14 { template <class T_14> struct V_14 { T_14 a_14; V_14() : a_14() {} T_14 g_14() const { return a_14; } }; template <class T_14> T_14 M_14(T_14 a_14) { return a_14; } }
int f_14() { n_14::V_14<int> v_14; return v_14.g_14() + n_14::M_14(3); }
template <class T_14> T_14 h_14(T_14 a_14) { n_14::V_14<T_14> v_14; return v_14.g_14() + n_14::M_14(a_14); } int k_14 = h_14(3);
namespace n_15 { template <class T_15> struct V_15 { T_15 g_15(T_15 a_15); typedef T_15 W_15; }; typedef int U_15; }
template <class T_15> T_15 n_15::V_15<T_15>::g_15(T_15 a_15) { U_15 u_15 = a_15; W_15 w_15 = u_15; return w_15; }
int k_15 = n_15::V_15<int>().g_15(3);
namespace n_16 { struct S_16 { S_16(int); ~S_16(); operator int(); int k_16; }; int Z_16; typedef int T_16; }
n_16::S_16::S_16(int a_16) : k_16(Z_16 + a_16) { T_16 b_16 = Z_16; k_16 += b_16; }
n_16::S_16::~S_16() { Z_16 = k_16; }
n_16::S_16::operator int() { T_16 b_16 = Z_16; return b_16; }
#include <cstdlib>
namespace n_17 { int abs(int); struct FILE { int a_17; }; }
int f_17(int a_17) { return abs(a_17); }
namespace n_18 { struct Q_18 { int k_18; }; int g_18(int *, Q_18); int g_18(Q_18 *); int h_18(n_18::Q_18[]); }
int f_18(n_18::Q_18 a_18, n_18::Q_18 *b_18) { int c_18 = 0; return g_18(&c_18, a_18) + g_18(b_18) + g_18(&a_18) + h_18(b_18); }
namespace n_19 { inline namespace v1_19 { typedef int T_19; int Z_19; } }
n_19::T_19 a_19 = n_19::Z_19;
namespace n_19 { T_19 b_19 = Z_19; }
extern "C" { namespace n_20 { int L_20(int); } }
int f_20() { return n_20::L_20(3); }
namespace n_21 { struct Q_21 { int Z_21; }; int Z_21; }
int f_21(n_21::Q_21 a_21, n_21::Q_21 *p_21) { n_21::Q_21 b_21 = { .Z_21 = 3 }; return a_21.Z_21 + p_21->Z_21 + b_21.Z_21; }
namespace n_22 { int Z_22; int g_22(); }
int f_22() { extern int Z_22; int g_22(); return Z_22 + g_22(); }
namespace n_23 { int Z_23; }
int f_23() { Z_23: goto Z_23; }
namespace n_24 { int Z_24; int Y_24; }
int f_24(int a_24) { int Z_24 = a_24, b_24 = Z_24; for (int Y_24 = 0; Y_24 < b_24; Y_24++) Z_24 += Y_24; if (int Y_24 = b_24) return Y_24; auto l_24 = [&](int Y_24) { return Y_24 + Z_24; }; return l_24(3); }
namespace n_25 { struct Q_25 { int k_25; }; struct R_25 : Q_25 { Q_25 q_25; }; }
struct S_25 : n_25::R_25 { int f_25() { Q_25 z_25 = q_25; return z_25.k_25 + k_25; } };
namespace n_26 { struct Q_26 { Q_26(); Q_26(const Q_26 &); int k_26; }; }
n_26::Q_26::Q_26() : k_26(0) {}
n_26::Q_26::Q_26(const Q_26 &o_26) : k_26(o_26.k_26) {}
namespace n_27 { class C_27 { friend int O_27(C_27); int k_27; }; int O_27(C_27 c_27) { return c_27.k_27; } int Z_27(int); }
int f_27(n_27::C_27 c_27) { return O_27(c_27); }
int n_27::Z_27(int a_27) { return a_27 ? Z_27(a_27 - 1) : 0; }
namespace a_28 { typedef int T_28; int Z_28; } namespace b_28 { using a_28::T_28; using a_28::Z_28; }
b_28::T_28 x_28 = b_28::Z_28;
namespace n_29 { typedef int T_29; } namespace m_29 { typedef n_29::T_29 T_29; T_29 x_29; } m_29::T_29 y_29;
namespace { typedef int T_30; int Z_30; struct Q_30 { int k_30; }; }
T_30 x_30 = Z_30; Q_30 q_30; int f_30() { return q_30.k_30 + Z_30; }
struct A_31 { typedef int T_31; T_31 a_31; T_31 g_31(T_31); struct I_31 { T_31 k_31; int m_31(); }; enum { X1_31, X2_31 }; static int s_31; };
A_31::T_31 A_31::g_31(T_31 a_31) { T_31 b_31 = a_31; return b_31 + X1_31 + s_31; }
int A_31::I_31::m_31() { T_31 b_31 = k_31; return b_31 + X2_31 + s_31; }
int A_31::s_31 = X2_31;
struct A_32 { typedef int T_32; enum { X1_32 }; static int s_32; void m_32(); };
struct B_32 : A_32 { T_32 a_32; int g_32() { return X1_32 + s_32; } int h_32(); };
int B_32::h_32() { T_32 b_32 = X1_32; return b_32 + s_32; }
struct A_33 { struct Q_33 { int k_33; }; };
struct Q_33 { int j_33; };
Q_33 x_33; int f_33() { Q_33 y_33; y_33.j_33 = 3; return x_33.j_33 + y_33.j_33; }
struct Q_34 { int j_34; };
struct A_34 { struct Q_34 { int k_34; }; int s_34; };
Q_34 x_34; int s_34; int f_34() { Q_34 y_34; y_34.j_34 = 3; return x_34.j_34 + y_34.j_34 + s_34; }
template <class T_35> struct A_35 { typedef T_35 U_35; U_35 a_35; U_35 g_35(U_35); struct I_35 { U_35 k_35; U_35 m_35(U_35); }; };
template <class T_35> typename A_35<T_35>::U_35 A_35<T_35>::g_35(U_35 b_35) { U_35 c_35 = b_35; return c_35; }
template <class T_35> typename A_35<T_35>::U_35 A_35<T_35>::I_35::m_35(U_35 b_35) { U_35 c_35 = b_35 + k_35; return c_35; }
int f_35() { A_35<int> a_35; A_35<int>::I_35 i_35; i_35.k_35 = 3; return a_35.g_35(3) + i_35.m_35(4); }
struct A_36 { int s_36; int g_36(); };
int f_36() { A_36 a_36; a_36.s_36 = 3; int s_36 = a_36.s_36; { int g_36 = s_36; s_36 = g_36; } return a_36.s_36 + s_36; }
struct A_37 { typedef int T_37; friend T_37 O_37(A_37) { T_37 x_37 = 3; return x_37; } };
int f_37() { return O_37(A_37()); }
struct S_38 { int u_38; };
int f_38(int u_38) { return u_38; } int g_38() { for (int u_38 = 0; u_38 < 3; u_38++) ; if (int u_38 = 3) return u_38; auto l_38 = [u_38 = 3] { return u_38; }; return l_38(); }
struct S_39 { int u_39; int g_39(int u_39) { return u_39 + this->u_39; } };
int f_39(S_39 *u_39) { return u_39->u_39 + u_39->g_39(3); }
struct S_40 { int errno1; int stdin1; };
extern int errno1;
int f_40() { return errno1; }
struct S_41 { int k_41; struct T_41 { int j_41; T_41 *n_41; } t_41; T_41 *p_41; };
int f_41(S_41 *s_41) { S_41::T_41 *q_41 = s_41->p_41; return q_41->n_41->j_41 + s_41->t_41.j_41; }
struct S_42 { union { int a_42; float b_42; }; struct { int c_42; } d_42; enum { X3_42 }; int f_42() { return a_42 + d_42.c_42 + X3_42; } };
int f_42(S_42 s_42) { return s_42.a_42 + S_42::X3_42; }
class C_43 { int a_43; int b_43; public: C_43(int a_43, int b_43) : a_43(a_43), b_43(b_43) {} int sum() const { return a_43 + b_43; } };
int f_43(int a_43) { int b_43 = a_43; C_43 c_43(a_43, b_43); return c_43.sum(); }
struct S_44 { typedef int T_44; T_44 a_44; }; struct R_44 { typedef S_44 T_44; T_44 b_44; };
int f_44() { R_44::T_44 x_44; x_44.a_44 = 3; S_44::T_44 y_44 = x_44.a_44; return y_44; }
struct S_45 { template <class U_45> U_45 g_45(U_45 a_45) { return a_45; } template <class U_45> struct V_45 { U_45 v_45; }; V_45<int> w_45; };
int f_45() { S_45 s_45; S_45::V_45<int> x_45; x_45.v_45 = 3; return s_45.g_45(3) + x_45.v_45; }
struct S_46 { static int N_46(); int k_46; };
static int N_46() { return 3; }
int S_46::N_46() { return ::N_46(); } int f_46() { return N_46() + S_46::N_46(); }
struct S_47 { int k_47; }; int f_47() { int S_47::*p_47 = &S_47::k_47; S_47 s_47; s_47.k_47 = 3; return s_47.*p_47; }
struct S_48 { int a_48, b_48; }; int f_48() { S_48 s_48 = { .a_48 = 1, .b_48 = 2 }; auto [a_48, b_48] = s_48; return a_48 + b_48; }
struct S_49 { int key; }; template <int key> int g_49() { return key; } int f_49() { return g_49<3>(); }
struct P_50 { int a_50, b_50; };
struct Q_50 { P_50 p_50; };
int f_50(P_50 (&G_50)[2]) { int s_50 = 0; for (auto &p_50 : G_50) s_50 += p_50.a_50; return s_50; }
struct P_51 { int a_51, b_51; };
struct Q_51 { P_51 p_51; };
int f_51(P_51 (&G_51)[2]) { int s_51 = 0; for (auto &p_51 : G_51) { s_51 += p_51.a_51; } return s_51; }
struct P_52 { int a_52, b_52; };
struct Q_52 { P_52 p_52; };
int f_52(P_52 (&G_52)[2]) { int s_52 = 0; for (P_52 p_52 : G_52) { s_52 += p_52.a_52; } return s_52; }
struct P_53 { int a_53, b_53; };
struct Q_53 { P_53 p_53; };
int f_53(P_53 (&G_53)[2]) { for (auto &[a1_53, b1_53] : G_53) { a1_53 += 10; } int s_53 = 0; for (P_53 p_53 : G_53) { s_53 += p_53.a_53; } return s_53; }
struct Q_54 { int p_54, q_54, r_54; };
int f_54(int a_54) { auto l_54 = [](int p_54) { return p_54; }; try { throw 3; } catch (int q_54) { return q_54; } if (int r_54 = a_54) return r_54; return l_54(3); }
struct Q_55 { int p_55, q_55, r_55; };
int f_55(Q_55 a_55) { auto [p_55, q_55, r_55] = a_55; return p_55 + q_55 + r_55; }
struct Q_56 { int p_56, q_56, r_56; };
template <class... A_56> int g_56(A_56... p_56) { return (p_56 + ...); }
int f_56() { return g_56(1, 2, 3); }
struct Q_57 { int p_57, q_57, r_57; };
int f_57(int a_57) { switch (int p_57 = a_57; p_57) { case 1: return p_57; } while (int q_57 = a_57--) return q_57; return 0; }
struct Q_58 { int p_58, q_58, r_58; };
int f_58(int a_58, int (*p_58)(int q_58), int r_58[a_58]) { return p_58(a_58) + r_58[0]; }
struct Q_59 { int p_59, q_59, r_59; };
int f_59(int a_59) { enum { p_59 = 3 }; enum E_59 { q_59 = p_59 }; return p_59 + q_59; }
template <class T_60> struct W_60 { T_60 t_60; };
struct Later;
W_60<Later> *wl;
struct Later { int q_60; };
int get(W_60<Later> *w_60) { return w_60->t_60.q_60; }
namespace n_61 { enum class F_61 : char { X_61, Y_61 }; struct S_61 { int k_61; }; enum E_61 { A1_61 }; }
enum class F_61 : char { X_61, Y_61 } f1_61 = F_61::Y_61;
struct S_61 { S_61 *p_61; int f_61(S_61); } s1_61; enum E_61 { A1_61, B1_61 = A1_61 } e_61 = A1_61;
namespace n_62 { enum class F_62 : char { X_62, Y_62 }; struct S_62 { int k_62; }; enum E_62 { A1_62 }; }
namespace m_62 { enum class F_62 : char { X_62, Y_62 } f1_62 = F_62::Y_62;
struct S_62 { S_62 *p_62; int f_62(S_62); } s1_62; enum E_62 { A1_62, B1_62 = A1_62 } e_62 = A1_62; }
namespace n_63 { template <class T_63> T_63 F_63(T_63 a_63) { return a_63; } template <class T_63> struct V_63 { T_63 k_63; }; }
template <class T_63> T_63 F_63(T_63 a_63) { return a_63 ? F_63<T_63>(a_63 - 1) + F_63(a_63 - 1) : 0; }
template <class T_63> struct V_63 { V_63<T_63> *p_63; V_63 *q_63; };
int k_63 = F_63(3); V_63<int> v_63;
namespace n_64 { template <class T_64> T_64 F_64(T_64 a_64) { return a_64; } template <class T_64> struct V_64 { T_64 k_64; }; }
namespace m_64 { template <class T_64> T_64 F_64(T_64 a_64) { return a_64 ? F_64<T_64>(a_64 - 1) + F_64(a_64 - 1) : 0; }
template <class T_64> struct V_64 { V_64<T_64> *p_64; V_64 *q_64; };
int k_64 = F_64(3); V_64<int> v_64; }
namespace n_65 { int F_65(int a_65) { return a_65; } typedef int T_65; }
int F_65(int a_65) { return a_65 ? F_65(a_65 - 1) : 0; }
struct T_65 { T_65 *t_65; }; T_65 x_65;
namespace n_66 { int F_66(int a_66) { return a_66; } }
static int F_66(int);
int g_66() { return F_66(3); }
static int F_66(int a_66) { return a_66; }
namespace n_67 { struct Q_67 { int k_67; }; }
int f_67() { struct Q_67 { Q_67 *p_67; int j_67; } x_67; x_67.j_67 = 3; Q_67 y_67; y_67.j_67 = 4; return x_67.j_67 + y_67.j_67; }
namespace n_68 { struct Q_68 { int k_68; }; }
struct A_68 { struct Q_68 { Q_68 *p_68; int j_68; } x_68; Q_68 y_68; };
namespace n_69 { struct Q_69 { int k_69; }; }
union Q_69 { int k_69; Q_69 *p_69; }; Q_69 x_69;
namespace n_70 { typedef int T_70; int Z_70; }
using T_70 = long; T_70 x_70; T_70 Z_70 = 3; T_70 y_70 = Z_70;
namespace n_71 { typedef int T_71; int Z_71; }
template <class T_71, int Z_71> struct V_71 { T_71 a_71[Z_71]; T_71 f_71() { return Z_71; } }; V_71<int, 3> v_71;
namespace n_72 { int Z_72; } int *Z_72, Y_72 = *Z_72;
namespace n_73 { int Z_73; } struct R_73 { int Z_73; R_73() : Z_73(3) {} int f_73() { return Z_73; } }; struct U_73 : R_73 { int g_73() { return Z_73; } };
template <class T_74> struct V_74 { T_74 g_74(T_74 a_74); typedef T_74 W_74; };
template <class T_74> T_74 V_74<T_74>::g_74(T_74 a_74) { W_74 w_74 = a_74; return w_74; }
int k_74 = V_74<int>().g_74(3);
template <class T_75> struct V_75 { typedef T_75 W_75; T_75 g_75(T_75 a_75); };
template <class T_75> T_75 V_75<T_75>::g_75(T_75 a_75) { W_75 w_75 = a_75; return w_75; }
int k_75 = V_75<int>().g_75(3);
template <class T_76> struct V_76 { typedef int W_76; T_76 g_76(T_76 a_76); };
template <class T_76> T_76 V_76<T_76>::g_76(T_76 a_76) { W_76 w_76 = a_76; return w_76; }
int k_76 = V_76<int>().g_76(3);
template <class T_77> struct V_77 { typedef T_77 W_77; T_77 g_77(T_77 a_77); };
template <class T_77> T_77 V_77<T_77>::g_77(T_77 a_77) { W_77 *w_77 = &a_77; return *w_77; }
int k_77 = V_77<int>().g_77(3);
template <class T_78> struct V_78 { typedef T_78 W_78; T_78 g_78(W_78 a_78); };
template <class T_78> T_78 V_78<T_78>::g_78(W_78 a_78) { return a_78; }
int k_78 = V_78<int>().g_78(3);
template <class T_79> struct V_79 { typedef T_79 W_79; T_79 g_79(T_79 a_79); };
template <class T_79> T_79 V_79<T_79>::g_79(T_79 a_79) { return (W_79) a_79; }
int k_79 = V_79<int>().g_79(3);
template <class T_80> struct V_80 { typedef T_80 W_80; T_80 g_80(T_80 a_80); };
template <class T_80> T_80 V_80<T_80>::g_80(T_80 a_80) { return W_80(a_80); }
int k_80 = V_80<int>().g_80(3);
template <class T_81> struct V_81 { struct W_81 { T_81 k_81; }; T_81 g_81(T_81 a_81); };
template <class T_81> T_81 V_81<T_81>::g_81(T_81 a_81) { W_81 w_81; w_81.k_81 = a_81; return w_81.k_81; }
int k_81 = V_81<int>().g_81(3);
template <class T_82> struct V_82 { using W_82 = T_82; T_82 g_82(T_82 a_82); };
template <class T_82> T_82 V_82<T_82>::g_82(T_82 a_82) { W_82 w_82 = a_82; return w_82; }
int k_82 = V_82<int>().g_82(3);
template <class T_83> struct V_83 { typedef T_83 W_83; V_83(T_83 a_83); W_83 k_83; };
template <class T_83> V_83<T_83>::V_83(T_83 a_83) { W_83 w_83 = a_83; k_83 = w_83; }
int k_83 = V_83<int>(3).k_83;
struct B0_84 { typedef int W_84; };
template <class T_84> struct V_84 : B0_84 { T_84 g_84(T_84 a_84); };
template <class T_84> T_84 V_84<T_84>::g_84(T_84 a_84) { W_84 w_84 = a_84; return w_84; }
int k_84 = V_84<int>().g_84(3);
template <class T_85> struct V_85 { struct I_85 { typedef T_85 W_85; T_85 g_85(T_85 a_85); }; };
template <class T_85> T_85 V_85<T_85>::I_85::g_85(T_85 a_85) { W_85 w_85 = a_85; return w_85; }
int k_85 = V_85<int>::I_85().g_85(3);
template <class T_86> struct V_86 { typedef T_86 W_86; W_86 g_86(W_86 a_86); };
template <class T_86> typename V_86<T_86>::W_86 V_86<T_86>::g_86(W_86 a_86) { W_86 w_86 = a_86; return w_86; }
int k_86 = V_86<int>().g_86(3);
namespace n_87 { template <class T_87> struct V_87 { typedef T_87 W_87; T_87 g_87(T_87 a_87); }; }
template <class T_87> T_87 n_87::V_87<T_87>::g_87(T_87 a_87) { W_87 w_87 = a_87; return w_87; }
int k_87 = n_87::V_87<int>().g_87(3);
template <class T_88> struct B0_88 { typedef T_88 W_88; };
template <class T_88> struct V_88 : B0_88<T_88> { T_88 g_88(T_88 a_88); };
template <class T_88> T_88 V_88<T_88>::g_88(T_88 a_88) { typename B0_88<T_88>::W_88 w_88 = a_88; return w_88; }
int k_88 = V_88<int>().g_88(3);
