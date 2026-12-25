// a parenthesis that an initializer, a return, a condition or a group leaves open, and calls whose arguments name nothing (1.6.214)
void f_1(int n_1) {
 memcpy(n_1;
 }
void f_2(int n_2) {
 strlen(n_2 n_2);
 }
void f_3(int n_3) {
 foo(n_3;
 }
void f_4(int n_4) {
 int k_4 = strlen(n_4; }
int f_5(int n_5) {
 return strlen(n_5; }
void f_6(int n_6) {
 memcpy(n_6;
 strlen(n_6 n_6);
 foo(n_6;
 }
void f_7(int n_7) {
 memcpy(n_7;
 n_7 = 3;
 strlen(n_7 n_7); }
void f_8(int n_8) {
 int k_8 = foo(zz; }
int f_9(int n_9) {
 return foo(zz; }
void f_10(int n_10) {
 n_10 = foo(zz; }
void f_11(int n_11) {
 int k_11 = foo(zz n_11); }
void f_12(int n_12) {
 int k_12 = (zz; }
void f_13(int n_13) {
 int k_13 = (foo(n_13) + 2; }
void f_14(int n_14) {
 if (foo(n_14) n_14 = 2; }
void f_15(int n_15) {
 n_15 = 2 + (foo(n_15) * 2; }
void f_16(int n_16) {
 int k_16 = foo(n_16)); n_16 = foo(n_16)); }
int h_17(int n_17,, int m_17) { return n_17; }
int h_18(int n_18 int m_18) { return n_18; }
int h_19(int n_19; int m_19) { return n_19; }
void g_20(int); void f_20(int n_20) {
 g_20(zz n_20); g_20(q1_20); }
void g_21(int, int); void f_21(int n_21) {
 g_21(zz, 3 n_21); g_21(q1_21); }
void g_22(int, int); void f_22(int n_22) {
 g_22(3, zz n_22); g_22(q1_22); }
void g_23(int, int); void f_23(int n_23) {
 g_23(3 n_23, zz); g_23(q1_23); }
void g_24(int, int); void f_24(int n_24) {
 g_24(3 n_24, zz); n_24 = 3 }
int g_25(int, int); void f_25(int n_25) {
 n_25 = g_25(zz 3) + 2; n_25 = q1_25; }
int g_26(int, int); void f_26(int n_26) {
 if (g_26(zz 3) > 2) n_26 = q1_26; }
void f_27(int n_27) {
 (int;
 n_27 = zz; }
void f_28(int n_28) {
 int (*p2_28)(int;
 n_28 = zz; }
void f_29(int n_29) {
 int (a_29;
 n_29 = zz; }
