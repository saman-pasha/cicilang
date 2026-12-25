// a postfix operator after a unary expression that takes none, a size's own type name, a distance for a pointer (1.6.214)
struct S_1 { int g_1(); int a_1; }; int f_1(int n_1) { return new S_1->g_1(); }
struct S_2 { int g_2(); int a_2; }; int f_2(int n_2) { return new S_2().a_2; }
struct S_3 { int g_3(); int a_3; }; int f_3(int n_3) { return new S_3()->a_3; }
struct S_4 { int g_4(); int a_4; }; int f_4(int n_4) { return sizeof(int)(3); }
struct S_5 { int g_5(); int a_5; }; int f_5(int n_5) { return alignof(int)[2]; }
struct S_6 { int g_6(); int a_6; }; int f_6(int n_6) { return noexcept(n_6)(3); }
struct S_7 { int g_7(); int a_7; }; int f_7(int n_7) { int *p_7 = new int[2]{1, 2}[1]; return 0; }
struct S_8 { int g_8(); int a_8; }; int f_8(int n_8) { return new S_8{}->a_8; }
void f_9(int n_9) { int *p_9 = sizeof(int); }
void f_10(int n_10) { int *p_10; p_10 = sizeof n_10; }
int *f_11(int n_11) { return _Alignof(int); }
void g_12(int *p_12); void f_12(int n_12) { g_12(sizeof(int)); }
void f_13(int n_13) { *sizeof(int); }
void f_14(int n_14) { int *p_14 = sizeof(int) + 1; }
void f_15(int n_15) { int *p_15 = sizeof(int) * sizeof(n_15); }
struct S_16 { int a_16; } s_16; void f_16(int n_16) { s_16 = sizeof(int); s_16 + sizeof(int); sizeof(int) + s_16; }
void f_17(int n_17) { int *p_17 = (sizeof(int)); int *q_17 = n_17 ? sizeof(int) : 3; int *r_17 = -sizeof(int); int *t_17 = ~sizeof(int); }
void f_18(int n_18, int *p_18) { if (p_18 == sizeof(int)) ; }
void f_19(int n_19, int *p_19) { if (p_19 == 3L_19) ; }
void f_20(int n_20, int *p_20) { if (p_20 == n_20) ; }
void f_21(int n_21, int *p_21) { bool b_21 = p_21 == sizeof n_21; b_21 = p_21 < sizeof(n_21); }
void f_22(int *p_22, int *q_22) { int *x_22 = p_22 - q_22; }
void f_23(int *p_23, int *q_23) { int *x_23; x_23 = p_23 - q_23; }
int *f_24(int *p_24, int *q_24) { return p_24 - q_24; }
void g_25(int *); void f_25(int *p_25, int *q_25) { g_25(p_25 - q_25); }
void f_26(int *p_26, int *q_26) { int *x_26 = p_26 - 1, *y_26 = p_26 - (q_26 - p_26); }
void f_27(int *p_27, int *q_27) { int *x_27(p_27 - q_27); int *y_27{p_27 - q_27}; }
