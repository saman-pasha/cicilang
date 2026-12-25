// a default argument's own faults, said where it stands whether a call takes it or none
struct A_1 { int m_1; int g_1(); static int s_1(); };
struct B_1 { int f_1(int a_1 = A_1::m_1); };
struct A_2 { int m_2; int g_2(); static int s_2(); };
struct B_2 { int f_2(int a_2 = A_2::g_2()); };
struct A_3 { int m_3; int g_3(); static int s_3(); };
struct B_3 { int f_3(int a_3 = A_3::s_3(1)); };
struct A_4 { int m_4; int g_4(); static int s_4(); };
struct B_4 { int f_4(int a_4 = A_4::s_4()); B_4(int b_4 = A_4::m_4); };
struct A_5 { int m_5; };
int f_5(int a_5 = A_5::m_5);
struct A_6 { int m_6; };
int f_6(int *a_6 = 3);
struct A_7 { int m_7; };
struct B_7 { int f_7(int *a_7 = 3); };
struct A_8 { int m_8; };
struct B_8 { B_8(int *a_8 = 3); };
struct A_9 { int m_9; };
struct B_9 { int f_9(A_9 a_9 = 3); };
struct A_10 { int m_10; };
struct B_10 { int f_10(int a_10 = A_10()); };
struct B_11 { int k_11; int f_11(int a_11 = k_11); };
struct B_12 { int k_12; int f_12(int a_12 = this->k_12); };
struct B_13 { int k_13(); int f_13(int a_13 = k_13()); };
struct B_14 { static int k_14(); int f_14(int a_14 = k_14(1)); };
struct B_15 { int f_15(int a_15 = 1 +  nosuch(2)); };
struct A_16 { int m_16; };
struct B_16 { int f_16(int a_16 = A_16().n_16); };
struct A_17 { int m_17; };
struct B_17 { int f_17(int &a_17 = 3); };
struct A_18 { int m_18; };
int f_18(int &a_18 = 3);
struct A_19 { int m_19; };
struct B_19 { int f_19(char a_19 = "a"); };
struct A_20 { int m_20; };
int f_20(int a_20, int b_20 = a_20);
struct A_21 { int m_21; };
struct B_21 { int f_21(int a_21, int b_21 = a_21); };
struct A_22 { int m_22; };
template <class T_22> struct B_22 { int f_22(int *b_22 = 3); };
struct A_23 { int m_23; };
template <class T_23> int f_23(int *b_23 = 3);
struct A_24 { int m_24; };
template <class T_24> struct B_24 { int f_24(int b_24 = nosuch); };
struct A_25 { int m_25; };
int f_25() { struct L_25 { int g_25(int *a_25 = 3); }; return 0; }
struct A_26 { explicit A_26(int); };
struct B_26 { int f_26(A_26 a_26 = 3); };
struct A_27 { int m_27; int g_27(); static int s_27(); };
struct B_27 { int f_27(int a_27 = A_27::s_27(1)); };
struct A_28 { int m_28; int g_28(); static int s_28(); };
int f_28(int a_28 = A_28::s_28(1));
struct A_29 { int m_29; int g_29(); static int s_29(); };
int f_29() { return A_29::s_29(1); }
struct A_30 { int m_30; int g_30(int); static int s_30(); };
int f_30(int a_30 = A_30().g_30());
struct A_31 { int m_31; int g_31(int); static int s_31(); };
int q_31(int);
int f_31(int a_31 = q_31());
struct A_32 { int m_32; int g_32(int); static int s_32(); };
int q_32(int);
struct B_32 { int f_32(int a_32 = q_32()); };
struct A_33 { int m_33; int g_33(int); static int s_33(); };
struct B_33 { static int q_33(int); int f_33(int a_33 = q_33()); };
struct A_34 { int m_34; int g_34(int); static int s_34(); };
struct B_34 { static int q_34(int); static int q_34(char *); int f_34(int a_34 = q_34()); };
struct B_35 { int k_35; int f_35(int a_35 = sizeof(k_35)); };
struct B_36 { int k_36; int f_36(int a_36 = sizeof(this)); };
struct B_37 { static const int k_37 = 3; enum { E1_37 = 4 }; int f_37(int a_37 = k_37 + E1_37); };
int g_37(B_37 b_37) { return b_37.f_37(); }
struct B_38 { static int k_38(); int f_38(int a_38 = k_38() + 1); };
int g_38(B_38 b_38) { return b_38.f_38(); }
struct B_39 { int f_39(int (*p_39)(int) = [](int q_39) { return q_39; }, int z_39 = 2); };
int g_39(B_39 b_39) { return b_39.f_39(); }
struct V_40 { int n_40; V_40(int a_40, int b_40); int size() const; }; struct B_40 { int f_40(V_40 v_40 = V_40(1, 2), int z_40 = V_40(1, 2).size()); };
int g_40(B_40 b_40) { return b_40.f_40(); }
struct V_41 { int n_41; V_41(int a_41, int b_41); int size() const; }; struct B_41 { int f_41(V_41 v_41 = V_41{1, 2}, const V_41 &z_41 = {1, 2}, int k_41 = (V_41(1,2), 3)); };
int g_41(B_41 b_41) { return b_41.f_41(); }
template <class T_42> struct B_42 { int f_42(T_42 v_42 = T_42(), int z_42 = sizeof(T_42), T_42 w_42 = T_42(3) + 1); };
int g_42(B_42<int> b_42) { return b_42.f_42(); }
template <class T_43> T_43 h_43(T_43 v_43 = T_43(), T_43 w_43 = T_43(3) + 1) { return v_43 + w_43; }
int g_43() { return h_43<int>(); }
struct B_44; int f_44(B_44 *b_44 = nullptr, int k_44 = 3 % 2, const char *s_44 = "a", int (*p_44)() = 0);
struct B_44 { int m_44; B_44(int = 3, B_44 *q_44 = new B_44(2)); };
int g_44() { return f_44(); }
int glob_45 = 3; int &r_45(int *p_45 = &glob_45, int z_45 = glob_45++, int y_45 = (glob_45 = 4)); int g_45() { return r_45(); }
struct B_46 { B_46(int, int = 2); operator int() const; }; int f_46(B_46 b_46 = 3, int k_46 = B_46(1), int j_46 = B_46(1) + 2);
int g_46() { return f_46(); }
int f_47(int a_47 = 1 ? throw 3 : 2); int g_47() { return f_47(); }
#include <cstdio>
int f_48() { return std::puts(); }
int f_49(int a_49 = this->x_49);
struct A_50 { int k_50; int f_50(int a_50 = this->k_50 + 1); int g_50(A_50 *p_50 = this); A_50(A_50 *q_50 = this); };
struct A_51 { int k_51; int f_51(int a_51 = ({ 3; })); };
int f_52(int a_52 = 1 % 2.0);
struct B_52 { int k_52(int q_52 = *3); };
struct A_53 { int m_53; };
template <class T_53> struct B_53 { int f_53(int a_53 = A_53().n_53); int g_53(T_53 b_53 = A_53().n_53); };
struct A_54 { int m_54; };
template <class T_54> int f_54(int a_54 = A_54().n_54, T_54 q_54 = A_54().n_54);
struct A_55 { int m_55; };
int f_55(int a_55 = A_55().n_55); int f_55(int a_55) { return a_55; }
struct A_56 { int m_56; };
int f_56(int a_56 = A_56().n_56) { return a_56; }
struct A_57 { int m_57; }; A_57 aa;
struct S_57 { S_57(int a_57 = aa.n_57, int b_57 = aa->m_57) { } }; S_57 s_57;
struct A_58 { int m_58; }; A_58 aa;
int f_58(int a_58 = aa()); int g_58(int b_58 = aa + 1); int h_58(int c_58 = !aa); int k_58(int c_58 = -aa); int l_58(int c_58 = *aa); int o_58(int c_58 = aa[1]);
int z_59(int); template <class T_59> struct V_59 { static int z_59(); typedef T_59 vt; int f_59(int a_59 = z_59(), vt v_59 = vt()); T_59 q_59; }; V_59<int> v_59; int g_59() { return v_59.f_59(); }
template <class T_60> struct W_60 { int m_60; enum { E1_60 = 4 }; }; template <class T_60> struct V_60 : W_60<T_60> { static int s_60(int a_60 = W_60<T_60>::E1_60 + 1, int b_60 = sizeof(T_60), int c_60 = V_60::s2_60()); static int s2_60() { return 0; } }; int g_60() { return V_60<int>::s_60(); }
template <class T_61, int N_61> int h_61(T_61 a_61, int b_61 = N_61 + 1, const T_61 &c_61 = T_61(), int d_61 = h2_61(3)) { return b_61; }
int h2_61(int); int g_61() { return h_61<int, 3>(1); }
struct B_62 { static int s_62(int a_62, int b_62 = s_62(1)); };
struct B_63 { static int s_63(int a_63, int b_63 = s_63(1)) { return a_63; } };
int g_63() { return B_63::s_63(1); }
struct B_64 { static int a_64(int x_64 = b_64()); static int b_64(int y_64 = 2); };
int g_64() { return B_64::a_64(); }
struct B_65 { static int b_65(int y_65 = 2); static int a_65(int x_65 = b_65()); };
int g_65() { return B_65::a_65(); }
struct B_66 { static int b_66(int y_66 = 2); static int a_66(int x_66 = b_66(), int z_66 = b_66() + 1); };
int g_66() { return B_66::a_66(); }
int b_67(int y_67 = 2); int a_67(int x_67 = b_67(), int z_67 = b_67() + 1);
int g_67() { return a_67(); }
void f_68(int *p_68 = "a"); 
