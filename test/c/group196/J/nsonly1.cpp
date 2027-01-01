// Names that only a namespace or a class not around the use declares (1.6.214): a type, a value, a call, a base, a template, the first name of a path.
namespace n_1 { struct Y_1 { }; }
abcde x_1;
namespace n_2 { struct Q_2 { int k_2; }; }
Q_2 *x_2;
namespace n_3 { typedef int Q_3; }
Q_3 x_3;
namespace n_4 { typedef int Q_4; }
int f_4(Q_4 a_4) { return a_4; }
namespace n_5 { typedef int Q_5; }
int f_5() { Q_5 a_5 = 3; return a_5; }
namespace n_6 { typedef int Q_6; }
int f_6() { return (Q_6) 3; }
namespace n_7 { typedef int Q_7; }
int f_7() { return sizeof(Q_7); }
namespace n_8 { typedef int Q_8; }
struct S_8 { Q_8 a_8; };
namespace n_9 { typedef int Q_9; }
struct S_9 { Q_9 f_9(); };
namespace n_10 { typedef int Q_10; }
typedef Q_10 R_10;
namespace n_11 { typedef int Q_11; }
using R_11 = Q_11;
namespace n_12 { typedef int Q_12; }
int f_12() { return new Q_12 ? 1 : 0; }
namespace n_13 { typedef int Q_13; }
template <class T_13> T_13 g_13(T_13 a_13) { Q_13 b_13 = 0; return a_13; }
namespace n_14 { struct Q_14 { int k_14; }; }
struct S_14 : Q_14 { };
namespace n_15 { struct Q_15 { int k_15; }; }
int f_15() { Q_15 q_15; return q_15.k_15; }
namespace n_16 { enum Q_16 { A1_16 }; }
Q_16 x_16;
namespace n_17 { enum Q_17 { A1_17 }; }
int f_17() { return A1_17; }
namespace n_18 { typedef int Q_18; }
namespace m_18 { Q_18 x_18; }
namespace n_19 { typedef int Q_19; }
int f_19() { Q_19 *p_19 = 0; return *p_19; }
namespace n_20 { typedef int Q_20; }
int f_20() { return Q_20(3); }
namespace n_21 { typedef int Q_21; }
int f_21() { return Q_21{3}; }
namespace n_22 { template <class T_22> struct Q_22 { T_22 k_22; }; }
Q_22<int> x_22;
namespace n_23 { int Z_23; }
int f_23() { return Z_23; }
namespace n_24 { int Z_24(); }
int f_24() { return Z_24(); }
namespace n_25 { typedef int Q_25; }
int f_25() { return static_cast<Q_25>(3); }
namespace n_26 { template <class T_26> struct Q_26 { T_26 k_26; }; }
Qa<int> x_26;
namespace n_27 { template <class T_27> struct Q_27 { T_27 k_27; }; }
int f_27() { Q_27<int> x_27; return x_27.k_27; }
namespace n_28 { template <class T_28> struct Q_28 { T_28 k_28; }; }
int f_28(Q_28<int> &x_28) { return x_28.k_28; }
namespace n_29 { template <class T_29> struct Q_29 { T_29 k_29; }; }
struct S_29 : Q_29<int> { };
namespace n_30 { template <class T_30> struct Q_30 { T_30 k_30; }; }
template <class T_30> struct S_30 { Q_30<T_30> k_30; };
namespace n_31 { template <class T_31> T_31 M_31(T_31 a_31) { return a_31; } }
int f_31() { return M_31(3); }
namespace n_32 { template <class T_32> T_32 M_32(T_32 a_32) { return a_32; } }
template <class T_32> T_32 f_32(T_32 a_32) { return M_32(a_32); }
int k_32 = f_32(3);
namespace n_33 { template <class T_33> using L_33 = T_33 *; }
Al<int> x_33;
namespace n_34 { template <class T_34> struct Q_34 { T_34 k_34; Q_34(T_34 a_34) : k_34(a_34) {} }; }
int f_34() { return Q_34(3).k_34; }
namespace n_35 { template <class T_35> constexpr T_35 V_35 = 3; }
int f_35() { return V_35<int>; }
namespace n_36 { int Z_36; }
int a_36 = Z_36;
namespace n_37 { const int Z_37 = 3; }
int a_37[Z_37];
namespace n_38 { const int Z_38 = 3; }
enum E_38 { X1_38 = Z_38 };
namespace n_39 { const int Z_39 = 3; }
struct S_39 { int a_39 : Z_39; int b_39[Z_39]; };
namespace n_40 { const int Z_40 = 3; }
int f_40(int a_40) { switch (a_40) { case Z_40: return 1; } return 0; }
namespace n_41 { int Z_41; }
int f_41(int a_41 = Z_41);
namespace n_42 { int Z_42; }
struct S_42 { int a_42 = Z_42; int f_42() { return Z_42; } };
namespace n_43 { int Z_43; }
int f_43() { Z_43 = 3; ++Z_43; int *p_43 = &Z_43; return *p_43; }
namespace n_44 { int Z_44(int); }
int f_44() { int (*p_44)(int) = Z_44; return p_44(3); }
namespace n_45 { int Z_45(int); }
int f_45(int a_45) { return Z_45(a_45); }
namespace n_46 { void Z_46(); }
int f_46() { Z_46(); return 0; }
namespace n_47 { int Z_47; }
int f_47() { return sizeof Z_47; }
namespace n_48 { int Z_48; }
int f_48() { if (Z_48) return 1; while (Z_48) ; return 0; }
namespace n_49 { int Z_49; }
auto l_49 = []() { return Z_49; };
namespace n_50 { int Z_50; }
template <class T_50> T_50 f_50(T_50 a_50) { return a_50 + Z_50; }
namespace n_51 { int Z_51; }
int a_51 = Z_51 + 1, b_51 = Z_51;
namespace n_52 { int Z_52; }
namespace m_52 { int g_52() { return Z_52; } }
namespace n_53 { int W_53; }
int f_53() { return W_53; }
namespace n_54 { namespace m_54 { int Z_54; } }
int f_54() { return Z_54; }
namespace n_55 { namespace m_55 { int Z_55; } int g_55() { return Z_55; } }
namespace n_56 { namespace m_56 { int W_56; } }
int f_56() { return W_56; }
namespace n_57 { int Z_57; } namespace m_57 { int Z_57; }
int f_57() { return Z_57; }
namespace n_58 { typedef int Q_58; } namespace m_58 { typedef int Q_58; }
Q_58 x_58; int f_58() { return x_58; }
namespace n_59 { int Z_59; int g_59(); }
int n_59::g_59() { return Z_59; }
int G_59() { return Z_59; }
namespace n_60 { typedef int T_60; T_60 g_60(T_60); }
T_60 n_60::g_60(T_60 a_60) { return a_60; }
namespace n_61 { template <class T_61> T_61 M_61(T_61 a_61) { return a_61; } }
template <class T_61> T_61 f_61(T_61 a_61) { return M_61(a_61); }
int k_61 = f_61(3);
namespace n_62 { struct Q_62 { static int s_62; }; }
int x_62 = Q_62::s_62;
namespace n_63 { namespace m_63 { int Z_63; } }
int x_63 = m_63::Z_63;
namespace n_64 { struct Q_64 { int g_64(); }; }
int Q_64::g_64() { return 3; }
namespace n_65 { struct Q_65 { typedef int T_65; }; }
Q_65::T_65 x_65;
namespace n_66 { namespace m_66 { typedef int T_66; } }
m_66::T_66 x_66; int f_66() { m_66::T_66 a_66 = 3; return a_66; }
namespace n_67 { template <class T_67> struct Q_67 { typedef int U_67; }; }
Qb<int>::U_67 x_67;
namespace n_68 { namespace m_68 { typedef int T_68; T_68 f_68(); } m_68::T_68 g_68() { return m_68::f_68(); } }
n_68::m_68::T_68 x_68 = n_68::g_68();
namespace n_69 { enum class E_69 { A1_69 }; }
int f_69(E_69 e_69) { return e_69 == E_69::A1_69; }
namespace n_70 { struct Q_70 { int k_70; }; int Z_70; }
int f_70() { n_70::Q_70 q_70; q_70.Z_70 = 3; return q_70.k_70; }
namespace n_71 { struct Q_71 { int k_71; }; }
int f_71(void *p_71) { return ((Q_71 *) p_71)->k_71; }
namespace n_72 { struct Q_72 { int k_72; }; }
int f_72() { Q_72 *p_72 = new Q_72; delete p_72; return 0; }
namespace n_73 { struct Q_73 { int k_73; }; }
int f_73() { try { throw 3; } catch (Q_73 &q_73) { return q_73.k_73; } return 0; }
namespace n_74 { struct Q_74 { int k_74; }; }
int f_74() { auto l_74 = [](Q_74 q_74) { return q_74.k_74; }; return 0; }
namespace n_75 { struct Q_75 { int k_75; }; }
template <class T_75> struct V_75 { }; V_75<Q_75> v_75;
namespace n_76 { struct Q_76 { int k_76; }; }
template <class T_76 = Q_76> struct V_76 { };
namespace n_77 { typedef int T_77; int Z_77; }
int f_77() { for (T_77 i_77 = 0; i_77 < Z_77; i_77++) ; return 0; }
namespace n_78 { struct Q_78 { int g_78(); }; }
int Q_78::g_78() { return 3; }
namespace n_79 { struct Q_79 { int g_79(); }; }
int f_79() { return 0; }
int Q_79::g_79() { return 3; }
namespace n_80 { struct Q_80 { Q_80(); }; }
Q_80::Q_80() { }
namespace n_81 { struct Q_81 { int k_81; }; }
int f_81(void *p_81) { return ((Q_81 *) p_81)->k_81; }
namespace n_82 { struct Q_82 { int k_82; }; }
int f_82(void *p_82) { return sizeof(Q_82 *); }
namespace n_83 { struct Q_83 { int k_83; }; }
int f_83(void *p_83) { return sizeof(Q_83); }
namespace n_84 { namespace m_84 { typedef int T_84; } }
m_84::T_84 x_84; int f_84() { m_84::T_84 a_84 = 3; return a_84; }
namespace n_85 { struct Q_85 { int g_85(); static int s_85; Q_85(); ~Q_85(); }; }
int Q_85::s_85 = 3;
namespace n_86 { struct Q_86 { int g_86(); static int s_86; Q_86(); ~Q_86(); }; }
Q_86::Q_86() { }
namespace n_87 { struct Q_87 { int g_87(); static int s_87; Q_87(); ~Q_87(); }; }
Q_87::~Q_87() { }
namespace n_88 { struct Q_88 { int g_88(); static int s_88; Q_88(); ~Q_88(); }; }
int Q_88::g_88() { return s_88; }
struct A_89 { struct Q_89 { int g_89(); }; };
int Q_89::g_89() { return 3; }
struct A_90 { struct Q_90 { int g_90(); }; };
Q_90 x_90;
struct A_91 { typedef int T_91; };
T_91 x_91;
struct A_92 { typedef int T_92; };
int f_92() { T_92 x_92 = 3; return x_92; }
struct A_93 { typedef int T_93; int Z_93; static int s_93; };
int f_93() { return s_93; }
struct A_94 { typedef int T_94; int Z_94; static int s_94; };
int f_94() { return Z_94; }
struct A_95 { enum E_95 { X1_95 }; };
int f_95() { return X1_95; }
struct A_96 { enum E_96 { X1_96 }; };
E_96 f_96();
struct A_97 { enum E_97 { X1_97 }; int g_97(); };
int f_97() { return g_97(); }
int f_98() { typedef int T_98; T_98 a_98 = 3; return a_98; }
T_98 x_98;
int f_99() { typedef int T_99; T_99 a_99 = 3; return a_99; }
int g_99() { T_99 x_99 = 3; return x_99; }
int f_100() { enum E_100 { X1_100 }; return X1_100; }
int g_100() { return X1_100; }
int f_101() { int Z_101 = 3; return Z_101; }
int g_101() { return Z_101; }
int f_102() { { int Z_102 = 3; } return Z_102; }
int f_103() { { typedef int T_103; } T_103 x_103 = 3; return x_103; }
template <class T_104> struct A_104 { typedef int U_104; };
U_104 x_104;
template <class T_105> T_105 f_105(T_105 a_105);
T_105 x_105;
