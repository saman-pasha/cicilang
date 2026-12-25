// a declaration's comma before what begins no declarator, in every scope (1.6.214)
struct U_1 { int a_1, };
int g_1() { return zz; }
struct U_2 { int a_2, ; int b_2; };
int g_2() { return zz; }
void f_3() { int a_3 = 1, int b_3 = 2;
 b_3 = "a"; }
int g_3() { return zz; }
int a_4 = 1, int b_4 = 2;
int g_4() { return zz; }
int a_5, float b_5;
int g_5() { return zz + b_5; }
void f_6() { int a_6, float b_6, c_6; char *p_6, const char *q_6 = 0;
 c_6 = 1; q_6 = 0; }
int g_6() { return zz; }
struct T_7 { int a_7, int b_7; };
int g_7() { struct T_7 t_7; t_7.b_7 = 1; return zz; }
void f_8() { int a_8, struct S_8 { int x_8; } b_8; }
int g_8() { return zz; }
void f_9() { int a_9, return; }
int g_9() { return zz; }
void f_10() { int a_10, ; int b_10,
 if (1) { } a_10 = "a"; }
int g_10() { return zz; }
int a_11, ; int b_11,
int c_11; int g_11() { return zz; }
int f_12() {
 int a_12 = 1,
 b_12 = 2,
 return a_12; }
int g_12() { return zz; }
int f_13() {
 int a_13 = 1,
 if (a_13) a_13 = "b";
 return a_13; }
int g_13() { return zz; }
int f_14() {
 int a_14 = 1,
 int b_14 = 2;
 b_14 = "a"; return a_14; }
int g_14() { return zz; }
int a_15,
int b_15;
int g_15() { b_15 = "a"; return zz; }
struct S_16 { int a_16,
 int b_16; };
int g_16() { return zz; }
typedef int T_17; int f_17() {
 int a_17,
 T_17 b_17; return a_17; }
int g_17() { return zz; }
int f_18() {
 int a_18,
 L_18: return a_18; }
int g_18() { return zz; }
int f_19() {
 int a_19, return a_19;
 int k_19 = "a"; return k_19; }
int g_19() { return zz; }
