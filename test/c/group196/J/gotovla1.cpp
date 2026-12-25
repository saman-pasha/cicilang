// a goto and a computed goto past variably modified types in C++ (1.6.214)
void f_1(int n_1) {
 void *p_1 = &&L_1;
 goto *p_1;
 int a_1[n_1];
 L_1: ; }
void f_2(int n_2) {
 void *p_2 = n_2 ? &&L_2 : &&M_2;
 goto *p_2;
 M_2: ;
 int a_2[n_2];
 L_2: ; }
int f_3(int n_3) {
 int a_3[n_3];
 a_3[0] = 4;
 void *p_3 = &&L_3;
 goto *p_3;
 L_3: return a_3[0]; }
int f_4(int n_4) {
 void *p_4 = &&L_4;
 L_4: ;
 int a_4[n_4];
 a_4[0] = 4;
 if (n_4-- > 3) goto *p_4;
 return a_4[0]; }
int f_5(int n_5) {
 void *p_5 = &&L_5;
 { int a_5[n_5];
 a_5[0] = 4;
 goto *p_5; }
 L_5: return n_5; }
int f_6(int n_6) {
 void *p_6 = &&L_6;
 { goto *p_6;
 { int a_6[n_6];
 a_6[0] = 4;
 L_6: n_6 = a_6[0]; } }
 return n_6; }
void k_7(int *);
void f_7(int n_7) {
 void *p_7 = &&L_7;
 goto *p_7;
 int a_7 __attribute__((cleanup(k_7))) = 3;
 L_7: ; }
void k_8(int *);
void f_8(int n_8) {
 int a_8 __attribute__((cleanup(k_8))) = 3;
 void *p_8 = &&L_8;
 goto *p_8;
 L_8: ; }
void f_9(int n_9) { goto L_9; int a_9[n_9]; L_9: ; }
void f_10(int n_10) { if (n_10)
 goto L_10;
 int a_10[n_10];
 a_10[0] = 1;
 L_10: ; }
void f_11(int n_11) {
 goto L_11;
 {
 int a_11[n_11];
 L_11: ; } }
void f_12(int n_12) {
 goto L_12;
 typedef int T_12[n_12];
 L_12: ; }
void f_13(int n_13) {
 goto L_13;
 int a_13[n_13];
 L_13: ;
 zz; }
void f_14(int n_14) {
 goto L_14;
 int (*p_14)[n_14];
 L_14: ;
 }
void f_15(int n_15) {
 goto L_15;
 int a_15[n_15];
 int b_15[n_15];
 L_15: ;
 goto L_15; }
int f_16(int n_16) {
 int a_16[n_16];
 goto L_16;
 L_16: return a_16[0]; }
int f_17(int n_17) {
 L_17: ;
 int a_17[n_17]; a_17[0] = 1;
 if (n_17--) goto L_17;
 return a_17[0]; }
int f_18(int n_18) {
 int k_18 = 0;
 if (n_18 > 3) goto out;
 { int a_18[n_18]; a_18[0] = 1; k_18 = a_18[0]; }
 out: return k_18; }
void f_19(int n_19) {
 void *p_19 = &&L_19;
 goto *p_19;
 int a_19[n_19];
 L_19: ; }
int f_20(int n_20) {
 int k_20 = ({
 goto L_20;
 int a_20[n_20];
 L_20: 0; });
 return k_20; }
void f_21(int n_21) {
 for (int i_21 = 0; i_21 < n_21; i_21++) {
 if (i_21) goto L_21;
 int a_21[n_21];
 a_21[0] = 1;
 L_21: ; } }
void f_22(int n_22) {
 L_22: ;
 int a_22[n_22];
 a_22[0] = 0;
 goto M_22;
 { int b_22[n_22];
 M_22: ; }
 goto L_22; }
void f_23(int n_23, int m_23) {
 goto L_23;
 int a_23[3][m_23];
 L_23: ; }
void f_24(int n_24) {
 void *p_24 = n_24 ? &&L_24 : &&M_24;
 goto *p_24;
 M_24: ;
 int a_24[n_24];
 L_24: ; }
void f_25(int n_25) {
 switch (n_25) { case 1: ;
 typedef int T_25[n_25];
 case 2: ; } }
void f_26(int n_26) {
 goto L_26;
 typedef int T_26[n_26];
 L_26: ; }
void f_27(int n_27) {
 goto L_27;
 typedef int T_27[n_27];
 T_27 a_27;
 L_27: ; }
void f_28(int n_28) {
 goto L_28;
 using T_28 = int[n_28];
 L_28: ; }
