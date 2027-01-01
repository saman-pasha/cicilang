// a record's body with no semicolon after it in C++ (1.6.214)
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
typedef int U_7; typedef struct S_7 { int a_7; } T_7
U_7 y_7;
int g_7(T_7 *p_7) { return y_7 + p_7->a_7; }
typedef struct S_8 { int a_8; } T_8
T_8 *y_8;
int g_8(T_8 *p_8) { return y_8->a_8 + p_8->a_8; }
typedef struct S_9 { int a_9; } T_9
T_9 y_9(T_9);
int g_9(T_9 *p_9) { return p_9->a_9; }
typedef struct S_10 { int a_10; } *T_10
T_10 y_10;
int g_10(T_10 p_10) { return p_10->a_10 + y_10->a_10; }
typedef struct S_11 { int a_11; } T_11[2]
T_11 y_11;
int g_11(T_11 p_11) { return p_11->a_11 + y_11->a_11; }
typedef struct S_12 { int a_12; } T_12
static T_12 y_12;
int g_12(T_12 *p_12) { return p_12->a_12 + y_12.a_12; }
enum E_13 { A_13 } x_13 y_13;
int g_13(void) { return x_13; }
typedef int U_14; void f_14(void) { struct S_14 { int a_14; } U_14; U_14.a_14 = 1; }
typedef int U_15; void f_15(void) { struct S_15 { int a_15; } U_15, *p_15; U_15.a_15 = 1; }
typedef int U_16; void f_16(void) { struct S_16 { int a_16; } U_16 = {1}; U_16.a_16 = 1; }
typedef int U_17; void f_17(void) { struct S_17 { int a_17; } U_17[2]; U_17[0].a_17 = 1; }
typedef int U_18; struct S_18 { int a_18; } U_18 *y_18;
typedef int U_19; struct S_19 { int a_19; } V_19 *y_19;
struct S_20 { int a_20; } int x_20;
struct S_21 { int a_21; } 3;
struct S_22 { int a_22; } V_22 3;
struct S_23 { int a_23; } V_23 int x_23;
struct S_24 { int a_24; } V_24 V_24;
struct S_25 { struct Q_25 { int b_25; } int x_25; int c_25; };
enum E_26 { A_26 } int x_26;
enum E_27 { A_27 } static int x_27;
struct S_28 { int a_28; } static int x_28;
struct S_29 { int a_29; } static x_29;
struct S_30 { int a_30; } + 3;
struct S_31 { int a_31; } { int b_31; };
struct S_32 { int a_32; } void g_32(void);
struct S_33 { int a_33; } struct Q_33 { int b_33; } q_33;
struct S_34 { int a_34; } typedef int T_34;
