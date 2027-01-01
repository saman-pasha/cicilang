// a declaration's comma before what begins no declarator, in every scope (1.6.214)
struct U_1 { int a_1, };
int g_1() { return zz; }
struct U_2 { int a_2, ; int b_2; };
int g_2() { return zz; }
struct U_3 { int a_3, *; int b_3; };
int g_3() { return zz; }
void f_4() { int a_4 = 1, int b_4 = 2;
 b_4 = "a"; }
int g_4() { return zz; }
int a_5 = 1, int b_5 = 2;
int g_5() { return zz; }
int a_6, float b_6;
int g_6() { return zz + b_6; }
void f_7() { int a_7, float b_7, c_7; char *p_7, const char *q_7 = 0;
 c_7 = 1; q_7 = 0; }
int g_7() { return zz; }
struct T_8 { int a_8, int b_8; };
int g_8() { struct T_8 t_8; t_8.b_8 = 1; return zz; }
void f_9() { int a_9, struct S_9 { int x_9; } b_9; }
int g_9() { return zz; }
void f_10() { int a_10, return; }
int g_10() { return zz; }
void f_11() { int a_11, ; int b_11,
 if (1) { } a_11 = "a"; }
int g_11() { return zz; }
int a_12, ; int b_12,
int c_12; int g_12() { return zz; }
int f_13() {
 int a_13 = 1,
 b_13 = 2,
 return a_13; }
int g_13() { return zz; }
int f_14() {
 int a_14 = 1,
 if (a_14) a_14 = "b";
 return a_14; }
int g_14() { return zz; }
int f_15() {
 int a_15 = 1,
 int b_15 = 2;
 b_15 = "a"; return a_15; }
int g_15() { return zz; }
int a_16,
int b_16;
int g_16() { b_16 = "a"; return zz; }
struct S_17 { int a_17,
 int b_17; };
int g_17() { return zz; }
typedef int T_18; int f_18() {
 int a_18,
 T_18 b_18; return a_18; }
int g_18() { return zz; }
int f_19() {
 int a_19,
 L_19: return a_19; }
int g_19() { return zz; }
int f_20() {
 int a_20, return a_20;
 int k_20 = "a"; return k_20; }
int g_20() { return zz; }
