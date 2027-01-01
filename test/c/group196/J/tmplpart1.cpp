// the parts of a template's dependent expressions that name nothing that depends
int f_1(int);
template<class T_1> int g_1(T_1 n_1) { return n_1 + f_1("a"); }
int f_2(int);
template<class T_2> int g_2(T_2 n_2) { T_2 x_2 = f_2("a"); return x_2; }
int f_3(int);
template<class T_3> int g_3(T_3 n_3) { int x_3 = n_3 + f_3("a"); return x_3; }
int f_4(int);
template<class T_4> int g_4(T_4 n_4) { n_4 += f_4("a"); return 0; }
int f_5(int);
template<class T_5> int g_5(T_5 n_5) { if (n_5 == f_5("a")) return 1; return 0; }
int f_6(int);
template<class T_6> int g_6(T_6 n_6) { n_6.h_6(f_6("a"), 3); return 0; }
int f_7(int);
template<class T_7> int g_7(T_7 n_7) { return n_7.h_7(f_7("a"), 3) + 2; }
struct S_8 { int k_8; };
template<class T_8> int g_8(T_8 n_8, S_8 *s_8) { return n_8 + s_8.k_8; }
struct S_9 { int k_9; };
template<class T_9> int g_9(T_9 n_9, S_9 *s_9) { return n_9 + s_9->j_9; }
struct S_10 { int k_10; };
template<class T_10> int g_10(T_10 n_10, S_10 *s_10) { s_10->j_10 = n_10; return 0; }
template<class T_11> int g_11(T_11 n_11) { int a_11[3]; a_11["x"] = n_11; return a_11[0]; }
template<class T_12> int g_12(T_12 n_12) { return (Q_12 *)n_12 != 0; }
template<class T_13> int g_13(T_13 n_13) { return n_13 + (int *)3.5; }
template<class T_14> int g_14(T_14 n_14) { int *p_14 = 0; return n_14 + *p_14 + p_14->x_14; }
template<class T_15> int g_15(T_15 n_15) { const int k_15 = 1; k_15 = n_15; return 0; }
template<class T_16> int g_16(T_16 n_16) { return n_16 + (1 << 40); }
template<class T_17> int g_17(T_17 n_17) { while (n_17 < f1_17(3)) n_17++; return 0; }
int f_18(int);
template<class T_18> struct C_18 { T_18 t_18; int m_18() { return t_18 + f_18("a"); } };
int f_19(int);
template<class T_19> struct C_19 { T_19 t_19; int m_19(); };
template<class T_19> int C_19<T_19>::m_19() { return t_19 + f_19("a"); }
int f_20(int);
template<class T_20> int g_20(T_20 n_20) { return n_20 + f_20("a"); }
int h_20() { return g_20(3); }
int f_21(int);
template<class T_21> int g_21(T_21 n_21) { return n_21 + f_21(2.5) + 3; }
int h_21() { return g_21(3); }
template<class T_22> int g_22(T_22 n_22) { int x_22; return n_22 + x_22; }
template<class T_23> int g_23(T_23 n_23) { int x_23[2]; x_23[0] = n_23; return x_23[0] + n_23; }
template<class T_24> int g_24(T_24 n_24) { return (Q_24 *)n_24 != 0; }
template<class T_25> int g_25(T_25 n_25) { return (Q_25)n_25 != 0; }
int f_26(int);
template<class T_26> int g_26(T_26 n_26) { int x_26 = f_26(2.5); return n_26 + x_26; }
int h_26() { return g_26(3); }
int f_27(int);
template<class T_27> int g_27(T_27 n_27) { return n_27 + f_27(2.5); }
int h_27() { return g_27(3); }
int f_28(int);
template<class T_28> int g_28(T_28 n_28) { return n_28 + f_28(2.5); }
int h_28() { return g_28(3) + g_28(3L_28); }
int f_29(int);
template<class T_29> int g_29(T_29 n_29) { return f_29(2.5); }
int h_29() { return g_29(3); }
int f_30(int);
template<class T_30> struct S_30 { int g_30(T_30 n_30) { return n_30 + f_30(2.5); } };
int h_30() { S_30<int> s_30; return s_30.g_30(3); }
int f_31(int);
template<class T_31> struct S_31 { int g_31(T_31 n_31) { int k_31 = f_31(2.5); return n_31 + k_31; } };
int h_31() { S_31<int> s_31; return s_31.g_31(3); }
template<class T_32> int g_32(T_32 n_32) { return n_32 + (1 << 40); }
int h_32() { return g_32(3); }
template<class T_33> int g_33(T_33 n_33) { int x_33 = 1 << 40; return n_33 + x_33; }
int h_33() { return g_33(3); }
template<class T_34> int g_34(T_34 n_34, int k_34) { return n_34 + (k_34 == 1L_34 ? 2 : 3); }
int h_34() { return g_34(3, 1); }
template<class T_35> int g_35(T_35 n_35, unsigned k_35) { return n_35 + (k_35 < 0 ? 2 : 3); }
int h_35() { return g_35(3, 1); }
template<class T_36> int g_36(T_36 n_36) { return n_36 + (1 << 40); }
int h_36() { return g_36(3); }
template<class T_37> int g_37(T_37 n_37) { return n_37 + (1 << -1); }
int h_37() { return g_37(3); }
template<class T_38> int g_38(T_38 n_38) { return n_38 + (1 / 0); }
int h_38() { return g_38(3); }
template<class T_39> int g_39(T_39 n_39) { return n_39 + (1 / 0); }
template<class T_40> int g_40(T_40 n_40, const char *s_40) { return n_40 + (s_40 == "a"); }
int h_40() { return g_40(3, "a"); }
template<class T_41> int g_41(T_41 n_41, const char *s_41) { return n_41 + (s_41 == "a"); }
template<class T_42> int g_42(T_42 n_42, int k_42) { return n_42 + (k_42 == k_42); }
int h_42() { return g_42(3, 1); }
template<class T_43> int g_43(T_43 n_43, int k_43) { return n_43 + (k_43 == k_43); }
template<class T_44> int g_44(T_44 n_44, int k_44) { return n_44 + (k_44 | 1 == 2); }
int h_44() { return g_44(3, 1); }
template<class T_45> int g_45(T_45 n_45, int k_45) { return n_45 + (k_45 & 1 == 2 ? 3 : 4); }
template<class T_46> int g_46(T_46 n_46, int k_46) { return n_46 + (k_46 = 3, 4); }
template<class T_47> int g_47(T_47 n_47, int k_47) { return n_47 + (3, k_47); }
int h_47() { return g_47(3, 1); }
template<class T_48> int g_48(T_48 n_48, int k_48) { return n_48 + (3, k_48); }
template<class T_49> int g_49(T_49 n_49, char c_49) { return n_49 + (c_49 == 300); }
template<class T_50> int g_50(T_50 n_50, char c_50) { return n_50 + (c_50 == 300); }
int h_50() { return g_50(3, 1); }
template<class T_51> int g_51(T_51 n_51, int *p_51) { return n_51 + (p_51 == 0L_51) + (&n_51 == nullptr); }
int h_51() { return g_51(3, nullptr); }
struct S_52 { int a_52; };
template<class T_52> int g_52(T_52 n_52, S_52 *p_52) { for (int i_52 = p_52->b_52; i_52 < n_52; i_52 += p_52->c_52) n_52++; return n_52; }
struct S_53 { int a_53; };
template<class T_53> int g_53(T_53 n_53, S_53 *p_53) { do n_53++; while (n_53 < p_53->c_53); switch (n_53 + p_53->d_53) { case 1: return 2; } return n_53; }
template<class T_54> int g_54(T_54 n_54) { return h_54(n_54, zz); }
template<class T_55> int g_55(T_55 n_55) { return h_55(n_55, zz.a_55); }
struct S_56 { int a_56; void m_56(); int o_56(int); int o_56(long); static int s_56(); };
template<class T_56> int g_56(T_56 n_56, S_56 *p_56) { p_56->o_56(n_56); n_56(p_56->m_56); return p_56->s_56() + n_56; }
int o_57(int); int o_57(long);
template<class T_57> int g_57(T_57 n_57) { n_57(o_57); n_57(&o_57); return n_57; }
template<class T_58> int g_58(T_58 n_58) { n_58({1, 2}); n_58 = {3}; n_58[{1}]; return n_58("a" "b", 'c', sizeof(int), nullptr); }
template<class T_59, int N_59> int g_59(T_59 n_59) { int a_59[N_59]; a_59[1] = 3; return n_59 + a_59[2] + N_59; }
int h_59() { return g_59<int, 4>(3); }
struct V_60 { int x_60; V_60 operator+(int) const; };
template<class T_60> int g_60(T_60 n_60, V_60 v_60) { return n_60 + (v_60 + 1).x_60 + (v_60 + v_60).x_60; }
