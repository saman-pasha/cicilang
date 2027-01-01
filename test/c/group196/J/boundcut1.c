// a declarator's bound that another token cuts, and parameters that a comma begins (1.6.214)
void f_1(int n_1) {
 int b_1[3]; b_1[n_1 = 2;
 n_1 = zz; }
void f_2(int n_2) {
 int b_2[3]; b_2[n_2;
 n_2 = zz; }
void f_3(int n_3) {
 int b_3[3]; n_3 = b_3[n_3 + 1;
 n_3 = zz; }
void f_4(int n_4) {
 int b_4[3]; n_4 = b_4[n_4] + b_4[n_4 * 2;
 n_4 = zz; }
void f_5(int n_5) {
 int b_5[3]; if (b_5[n_5) n_5 = 2;
 n_5 = zz; }
void f_6(int n_6) {
 int b_6[3]; n_6 = (b_6[n_6);
 n_6 = zz; }
void f_7(int n_7) {
 int b_7[3]; f_7(b_7[n_7);
 n_7 = zz; }
void f_8(int n_8) {
 int b_8[3]; int k_8 = b_8[n_8;
 n_8 = zz; }
int f_9(int n_9) {
 int b_9[3]; return b_9[n_9;
 n_9 = zz; }
void f_10(int n_10) {
 int b_10[3]; b_10[n_10 += 2;
 n_10 = zz; }
void f_11(int n_11) {
 int b_11[3; b_11[n_11] = 2;
 n_11 = zz; }
void f_12(int n_12) {
 int b_12[3 = {1, 2}; b_12[n_12] = 2;
 n_12 = zz; }
int b_13[3;
int k_13 = zz;
int b_14[3 = {1, 2};
int k_14 = zz;
struct S_15 { int b_15[3; };
int k_15 = zz;
void f_16(int n_16) {
 int b_16[3)];
 n_16 = zz; }
void f_17(int n_17) {
 int b_17[3], c_17[2; n_17 = 1;
 n_17 = zz; }
int h_18(, int n_18) { return n_18; }
int h_19(, int n_19);
int k_19 = zz + h_19(1);
int h_20(, int n_20) {
 return n_20 + q_20; }
int k_20 = zz;
void f_21(void) {
 int h_21(, int n_21);
 h_21(zz); }
void f_22(int n_22) {
 int b_22[3, 4];
 n_22 = zz; }
int b_23[3, 4];
int k_23 = zz;
void f_24(int b_24[3, 4]) {
 b_24[0] = zz; }
void f_25(int b_25[3, int n_25);
int k_25 = zz;
void f_26(int b_26[3, int n_26) {
 n_26 = zz; }
void f_27(int b_27[, int n_27) {
 n_27 = zz; }
void f_28(int b_28[3 int n_28) {
 n_28 = zz; }
void f_29(int b_29], int n_29) {
 n_29 = zz; }
void f_30(int b_30[3], int n_30]) {
 n_30 = zz; }
void f_31(int b_31[3) {
 b_31[0] = zz; }
