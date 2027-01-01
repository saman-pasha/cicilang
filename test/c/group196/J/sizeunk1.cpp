// a type's name that nothing declares in a size's, an alignment's and a cast's parentheses
int a_1[sizeof(Q_1 *)];
int a_2[sizeof(Q_2)];
int a_3[zz];
int f_4(void) { int a_4[sizeof(Q_4 *)]; return 0; }
int f_5(void) { int a_5[zz]; return 0; }
int f_6(void) { static int a_6[sizeof(Q_6 *)]; return 0; }
typedef int A_7[sizeof(Q_7 *)];
int f_8(int a_8[sizeof(Q_8 *)]);
enum { E_9 = sizeof(Q_9 *) };
struct S_10 { int a_10 : sizeof(Q_10 *); };
int f_11(int n_11) { switch (n_11) { case sizeof(Q_11 *): return 1; } return 0; }
int g_12(int n_12) { return sizeof(Q_12 *); }
int g_13(int n_13) { return sizeof(Q_13); }
int g_14(int n_14) { return (long)(Q_14 *)n_14; }
int g_15(int n_15) { return (Q_15 *)n_15 != 0; }
int a_16 = sizeof(Q_16 *);
int g_16(int n_16) { return zz; }
int a_17[sizeof(Q_17 *)];
int g_17(int n_17) { return zz; }
int g_18(int n_18) { return sizeof(const Q_18 *); }
template<class T_19> int g_19(T_19 n_19) { return sizeof(Q_19 *) + zz; }
template<class T_20> int g_20(T_20 n_20) { return (Q_20 *)n_20 != 0; }
struct S_21 { int g_21(int n_21) { return sizeof(Q_21 *); } };
struct S_22 { int a_22[sizeof(Q_22 *)]; };
struct S_23 { static const int k_23 = sizeof(Q_23 *); };
int g_24(int n_24) { return static_cast<Q_24 *>(0) != 0; }
int g_25(int n_25) { return new Q_25 != 0; }
int g_26(int n_26) { return noexcept(Q_26(n_26)); }
int g_27(int n_27) { return zz + (Q_27)n_27; }
int g_28(int n_28) { return g_28((Q_28)n_28, zz) + yy; }
int g_29(int n_29) { return ((Q_29)n_29) + zz; }
int g_30(int n_30) { return (Q_30)(n_30) + zz; }
int g_31(int n_31) { return (Q_31)yy + zz; }
int g_32(int n_32) { return sizeof(Q_32) + zz; }
int g_33(int n_33) { return sizeof(Q_33 *) + zz; }
int g_34(int n_34) { return sizeof(struct Q_34) + zz; }
