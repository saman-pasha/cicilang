// a record's body with no semicolon after it (1.6.214)
struct S_1 { int a_1; } x_1 y_1;
int g_1(void) { return x_1.a_1; }
struct S_2 { int a_2; } x_2
y_2;
int g_2(void) { return x_2.a_2; }
typedef int U_3; struct S_3 { int a_3; } x_3
U_3 y_3;
int g_3(void) { return x_3.a_3 + y_3; }
struct S_4 { int a_4; }
U_4 y_4;
int g_4(void) { return y_4; }
typedef int U_5; struct S_5 { int a_5; }
U_5 y_5;
int g_5(void) { return y_5; }
typedef int U_6; struct S_6 { int a_6; }
U_6 *y_6;
int g_6(void) { return *y_6; }
typedef struct S_7 { int a_7; } T_7
T_7 *y_7;
int g_7(T_7 *p_7) { return y_7->a_7 + p_7->a_7; }
typedef struct S_8 { int a_8; } T_8
T_8 y_8(T_8);
int g_8(T_8 *p_8) { return p_8->a_8; }
typedef struct S_9 { int a_9; } *T_9
T_9 y_9;
int g_9(T_9 p_9) { return p_9->a_9 + y_9->a_9; }
typedef struct S_10 { int a_10; } T_10[2]
T_10 y_10;
int g_10(T_10 p_10) { return p_10->a_10 + y_10->a_10; }
typedef struct S_11 { int a_11; } T_11
static T_11 y_11;
int g_11(T_11 *p_11) { return p_11->a_11 + y_11.a_11; }
enum E_12 { A_12 } x_12 y_12;
int g_12(void) { return x_12; }
typedef int U_13; void f_13(void) { struct S_13 { int a_13; } U_13; U_13.a_13 = 1; }
typedef int U_14; void f_14(void) { struct S_14 { int a_14; } U_14, *p_14; U_14.a_14 = 1; }
typedef int U_15; void f_15(void) { struct S_15 { int a_15; } U_15 = {1}; U_15.a_15 = 1; }
typedef int U_16; void f_16(void) { struct S_16 { int a_16; } U_16[2]; U_16[0].a_16 = 1; }
typedef int U_17; void f_17(void) { struct S_17 { int a_17; } U_17(void); }
typedef int U_18; struct S_18 { int a_18; } U_18(void);
typedef int U_19; struct S_19 { int a_19; } U_19 *y_19;
typedef int U_20; struct S_20 { int a_20; } V_20 *y_20;
struct S_21 { int a_21; } int x_21;
struct S_22 { int a_22; } 3;
struct S_23 { int a_23; } V_23 3;
struct S_24 { int a_24; } V_24 int x_24;
struct S_25 { int a_25; } V_25 V_25;
struct S_26 { struct Q_26 { int b_26; } V_26 x_26; int c_26; };
enum E_27 { A_27 } int x_27;
enum E_28 { A_28 } static int x_28;
struct S_29 { int a_29; } static int x_29;
struct S_30 { int a_30; } static x_30;
struct S_31 { int a_31; } const x_31;
struct S_32 { int a_32; } const int x_32;
struct S_33 { int a_33; } + 3;
struct S_34 { int a_34; } { int b_34; };
struct S_35 { int a_35; } void g_35(void);
struct S_36 { int a_36; } struct Q_36 { int b_36; } q_36;
struct S_37 { int a_37; } typedef int T_37;
