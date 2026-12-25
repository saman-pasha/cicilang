// a type's name that nothing declares in a cast's and a size's parentheses
int g_1(int n_1) { return (Q_1)n_1 + zz; }
int g_2(int n_2) { return zz + (Q_2)n_2; }
int g_3(int n_3) { return zz + (Q_3)n_3 + yy; }
int g_4(int n_4) { n_4 = (Q_4)n_4 + zz; return yy; }
int g_5(int n_5) { int a_5 = (Q_5)n_5 + zz, b_5 = yy; return a_5 + b_5; }
int g_6(int n_6) { if ((Q_6)n_6 + zz) return yy; return n_6; }
int g_7(int n_7) { return g_7((Q_7)n_7, zz) + yy; }
int g_8(int n_8) { return (Q_8)yy + zz; }
int g_9(int n_9) { return (Q_9 *)n_9 + zz; }
int g_10(int n_10) { return sizeof(Q_10) + zz; }
int g_11(int n_11) { return sizeof(Q_11 *) + zz; }
int g_12(int n_12) { return sizeof(struct Q_12) + zz; }
int g_13(int n_13) { while ((Q_13)n_13) zz; return n_13; }
int g_14(int n_14) { int a_14[3] = {(Q_14)n_14, zz, 1}; return a_14[0] + yy; }
int a_15[sizeof(Q_15 *)];
int a_16[sizeof(Q_16)];
int a_17[zz];
int f_18(void) { int a_18[sizeof(Q_18 *)]; return 0; }
int f_19(void) { int a_19[zz]; return 0; }
int f_20(void) { static int a_20[sizeof(Q_20 *)]; return 0; }
typedef int A_21[sizeof(Q_21 *)];
int f_22(int a_22[sizeof(Q_22 *)]);
enum { E_23 = sizeof(Q_23 *) };
struct S_24 { int a_24 : sizeof(Q_24 *); };
int f_25(int n_25) { switch (n_25) { case sizeof(Q_25 *): return 1; } return 0; }
struct S90 { int a, b; };
int f90(int n) { return (struct S90){ (Q90) n, z90 }.a + z91; }
