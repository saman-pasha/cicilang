// a postfix operator after a unary expression that takes none, a string literal and a size as places, a size's own type name (1.6.214)
void f_1(int n_1) { sizeof(int) = 3; }
void f_2(int n_2) { sizeof n_2 = 3; }
void f_3(int n_3) { _Alignof(int) = 2; }
void f_4(int n_4) { sizeof(int)++; }
void f_5(int n_5) { sizeof n_5++; ++sizeof(int); }
void f_6(int n_6) { &sizeof(int); &sizeof n_6; }
void f_7(int n_7) { (void)n_7 = 1; (int)n_7++; ++(int)n_7; (int)n_7 += 1; &(int)n_7; }
void f_8(int n_8) { "a"++; }
void f_9(int n_9) { ++"a"; "a" += 1; }
void f_10(int n_10) { const int c_10 = 1; c_10--; "a"++; n_10 = 2; "a" = 0; }
void f_11(int n_11) { sizeof(int)++; }
void f_12(int n_12) { n_12 = sizeof(int)[0]; }
void f_13(int n_13) { n_13 = sizeof(int)(3); }
void f_14(int n_14) { n_14 = _Alignof(int)++; }
void f_15(int n_15) { n_15 = _Alignof(int)(3); }
void f_16(int n_16) { n_16 = sizeof(int)->a_16; }
void f_17(int n_17) { n_17 = sizeof(int)--; }
void f_18(int n_18) { int *p_18 = sizeof(int); }
void f_19(int n_19) { int *p_19; p_19 = sizeof n_19; }
int *f_20(int n_20) { return _Alignof(int); }
void g_21(int *p_21); void f_21(int n_21) { g_21(sizeof(int)); }
void f_22(int n_22) { *sizeof(int); }
void f_23(int n_23) { int *p_23 = sizeof(int) + 1; }
void f_24(int n_24) { int *p_24 = sizeof(int) * sizeof(n_24); }
struct S_25 { int a_25; } s_25; void f_25(int n_25) { s_25 = sizeof(int); s_25 + sizeof(int); sizeof(int) + s_25; }
struct S_26 { int a_26; } s_26; void f_26(int n_26) { struct S_26 t_26 = sizeof(int); }
void f_27(int n_27) { int *p_27 = (sizeof(int)); int *q_27 = n_27 ? sizeof(int) : 3; int *r_27 = -sizeof(int); int *t_27 = ~sizeof(int); }
void f_28(int *p_28, int *q_28) { int *x_28 = p_28 - q_28; *(p_28 - q_28); (p_28 - q_28)(1); }
void f_29(int n_29, int *p_29) { switch (n_29) { case 1: ; } p_29 = sizeof(int); if (p_29 == sizeof(int)) ; }
