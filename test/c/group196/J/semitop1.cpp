// a declarator that no semicolon ends before the next declaration (1.6.214)
void f_1(int p_1) {
 int g_1 __attribute__((unused))
 int h_1;
 p_1 = zz; }
void f_2(int p_2) {
 int a_2[2] = {1, 2}
 int h_2;
 p_2 = zz; }
void f_3(int p_3) {
 int a_3[2] = {1, 2}
 return;
 p_3 = zz; }
void f_4(int p_4) {
 int a_4[2] = {1, 2}
 p_4 = 2;
 p_4 = zz; }
void f_5(int p_5) {
 int g_5 __attribute__((unused))
 p_5 = 2;
 p_5 = zz; }
void f_6(int p_6) {
 int (*fp)(int) = 0
 int h_6;
 p_6 = zz; }
void f_7(int p_7) {
 struct S_7 { int a_7; }
 int h_7;
 p_7 = zz; }
void f_8(int p_8) {
 int h_8(int)
 int k_8;
 p_8 = zz; }
int g_9[3] = {1, 2}
void f_9(int p_9) {
 p_9 = zz; }
int g_10[3] = {1, 2}
typedef int T_10;
void f_10(int p_10) {
 p_10 = zz; }
int (*fp)(int)
void f_11(int p_11) {
 p_11 = zz; }
int (*fp)(int) = 0
void f_12(int p_12) {
 p_12 = zz; }
int g_13 __attribute__((unused))
struct S_13 { int a_13; } s_13;
void f_13(int p_13) {
 p_13 = zz; }
int g_14(int) __attribute__((unused))
struct S_14 { int a_14; } s_14;
void f_14(int p_14) {
 p_14 = zz; }
struct S_15 { int a_15; };
struct S_15 g_15 = {1}
struct S_15 h_15 = {2}
void f_15(int p_15) {
 p_15 = zz; }
struct S_16 { int a_16; };
struct S_16 g_16[] = { {1}, {2} }
static int h_16;
void f_16(int p_16) {
 p_16 = zz; }
int g_17 asm("gg")
int h_17;
void f_17(int p_17) {
 p_17 = zz; }
int g_18[2]
int h_18;
void f_18(int p_18) {
 p_18 = zz; }
int g_19[2][3], *q_19
int h_19;
void f_19(int p_19) {
 p_19 = zz; }
extern int g_20(int, char *)
extern int h_20;
void f_20(int p_20) {
 p_20 = zz; }
int g_21(int a_21)
struct S_21 { int a_21; } s_21;
int h_21;
int g_22[2]
struct S_22 { int a_22; } s_22;
int h_22;
int g_23
struct S_23 { int a_23; } s_23;
int h_23;
int g_24 __attribute__((unused))
struct S_24 { int a_24; };
int h_24;
int g_25 __attribute__((unused))
enum S_25 { A_25 } s_25;
int h_25;
typedef long ai
int f1_26(int p_26) { return p_26; }
struct S_27 { int a_27; } s_27
int f1_27(int p_27) { return p_27; }
int g_28(int)
int f1_28(int p_28) { return p_28; }
extern int g_29
int f1_29(int p_29) { return p_29; }
int g_30 __attribute__((unused))
int f1_30(int p_30) { return p_30; }
int g_31 = 3
int f1_31(int p_31) { return p_31; }
int g_32[3] = {1, 2}
int f1_32(int p_32) { return p_32; }
int g_33(int) __attribute__((unused))
int f1_33(int p_33) { return p_33; }
enum { A_34, B_34 }
int f1_34(int p_34) { return p_34; }
int g_35, h_35
int f1_35(int p_35) { return p_35; }
