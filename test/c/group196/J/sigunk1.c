// a type's name that nothing declares in a function's signature
int g_1(Q_1 x_1) { return zz; }
int g_2(Q_2 *x_2) { return zz; }
int g_3(Q_3 *x_3) { return yy + zz; }
int g_4(Q_4 *x_4) { int a_4 = yy; return a_4 + zz; }
int g_5(Q_5 x_5) { int a_5 = yy; return a_5 + zz; }
int g_6(Q_6 x_6) { int a_6 = yy;
 return a_6 + zz; }
int g_7(int k_7, Q_7 x_7) { return zz + k_7; }
int g_8(int k_8,
 Q_8 x_8) {
 return zz + k_8; }
Q_9 g_9(int k_9) { return zz + k_9; }
Q_10 *g_10(int k_10) { return zz + k_10; }
int g_11(Q_11 x_11) { return x_11; }
int g_12(Q_12 x_12) { return *x_12; }
int g_13(Q_13 x_13) { int *p_13 = 3; return *p_13; }
Q_14 g_14(int k_14) {
 return "a"; }
Q_15 g_15(int k_15) {
 return; }
Q_16 g_16(int k_16) {
 k_16 = zz; }
Q_17 g_17(int k_17) {
 return zz + k_17; }
Q_18 *g_18(int k_18) {
 return 3; }
Q_19 *g_19(int k_19) {
 return zz; }
struct s_20 { int a_20; };
Q_20 g_20(struct s_20 s_20) {
 return s_20; }
Q_21 g_21(int k_21) {
 return k_21; }
int h_21(void) { return g_21(1, 2) + zz; }
int g_22(Q_22 *x_22) {
 int k_22 = *x_22;
 return x_22->a_22 + k_22; }
int g_23(Q_23 *x_23, int n_23) {
 int *k_23 = x_23;
 x_23 = 3;
 return x_23 + zz; }
int g_24(Q_24 x_24) { return zz; }
int g_25(Q_25 x_25) { return zz; }
int A_25;
int g_26(int n_26) { return sizeof(Q_26) + zz; }
int g_27(int n_27) { return (Q_27)n_27 + zz; }
int g_28(Q_28 *x_28, int k_28) { return zz + k_28; }
int g_29(int k_29, Q_29 *x_29) { return zz + k_29; }
