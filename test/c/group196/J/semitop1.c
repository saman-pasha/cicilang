// a declarator that no semicolon ends before the next declaration (1.6.214)
void f_1(int p_1) {
 int g_1 __attribute__((unused))
 int h_1;
 p_1 = zz; }
void f_2(int p_2) {
 int (*fp)(int)
 int h_2;
 p_2 = zz; }
void f_3(int p_3) {
 int a_3[2] = {1, 2}
 int h_3;
 p_3 = zz; }
void f_4(int p_4) {
 int a_4[2] = {1, 2}
 return;
 p_4 = zz; }
void f_5(int p_5) {
 int a_5[2] = {1, 2}
 p_5 = 2;
 p_5 = zz; }
void f_6(int p_6) {
 int g_6 __attribute__((unused))
 p_6 = 2;
 p_6 = zz; }
void f_7(int p_7) {
 int (*fp)(int)
 p_7 = 2;
 p_7 = zz; }
void f_8(int p_8) {
 int (*fp)(int) = 0
 int h_8;
 p_8 = zz; }
void f_9(int p_9) {
 struct S_9 { int a_9; }
 int h_9;
 p_9 = zz; }
void f_10(int p_10) {
 int h_10(int)
 int k_10;
 p_10 = zz; }
void f_11(int p_11) {
 typedef int T_11[3]
 T_11 k_11;
 p_11 = zz; }
int g_12[3] = {1, 2}
void f_12(int p_12) {
 p_12 = zz; }
int g_13[3] = {1, 2}
typedef int T_13;
void f_13(int p_13) {
 p_13 = zz; }
int (*fp)(int)
void f_14(int p_14) {
 p_14 = zz; }
int (*fp)(int) = 0
void f_15(int p_15) {
 p_15 = zz; }
int g_16 __attribute__((unused))
struct S_16 { int a_16; } s_16;
void f_16(int p_16) {
 p_16 = zz; }
int g_17(int) __attribute__((unused))
struct S_17 { int a_17; } s_17;
void f_17(int p_17) {
 p_17 = zz; }
struct S_18 { int a_18; };
struct S_18 g_18 = {1}
struct S_18 h_18 = {2}
void f_18(int p_18) {
 p_18 = zz; }
struct S_19 { int a_19; };
struct S_19 g_19[] = { {1}, {2} }
static int h_19;
void f_19(int p_19) {
 p_19 = zz; }
int g_20 asm("gg")
int h_20;
void f_20(int p_20) {
 p_20 = zz; }
int g_21[2]
int h_21;
void f_21(int p_21) {
 p_21 = zz; }
int g_22[2][3], *q_22
int h_22;
void f_22(int p_22) {
 p_22 = zz; }
extern int g_23(int, char *)
extern int h_23;
void f_23(int p_23) {
 p_23 = zz; }
int g_24(int a_24)
struct S_24 { int a_24; } s_24;
int h_24;
int g_25[2]
struct S_25 { int a_25; } s_25;
int h_25;
int g_26
struct S_26 { int a_26; } s_26;
int h_26;
int g_27 __attribute__((unused))
struct S_27 { int a_27; };
int h_27;
int g_28 __attribute__((unused))
enum S_28 { A_28 } s_28;
int h_28;
typedef long ai
int f1_29(int p_29) { return p_29; }
struct S_30 { int a_30; } s_30
int f1_30(int p_30) { return p_30; }
int g_31(int)
int f1_31(int p_31) { return p_31; }
extern int g_32
int f1_32(int p_32) { return p_32; }
int g_33 __attribute__((unused))
int f1_33(int p_33) { return p_33; }
int g_34 = 3
int f1_34(int p_34) { return p_34; }
int g_35[3] = {1, 2}
int f1_35(int p_35) { return p_35; }
int g_36(int) __attribute__((unused))
int f1_36(int p_36) { return p_36; }
enum { A_37, B_37 }
int f1_37(int p_37) { return p_37; }
int g_38, h_38
int f1_38(int p_38) { return p_38; }
