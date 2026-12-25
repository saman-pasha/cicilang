// a write through a pointer or a reference to const that a member or a capture is (1.6.214)
void f_1(int n_1) { const char *cs = "a"; auto l_1 = [&] { *cs = 'a'; }; }
void f_2(int n_2) { const char *cs = "a"; auto l_2 = [=] { *cs = 'a'; }; }
void f_3(int n_3) { const char *cs = "a"; auto l_3 = [&] { cs[0] = 'a'; }; }
void f_4(int n_4) { const char *cs = "a"; auto l_4 = [&] { ++*cs; *cs += 1; }; }
void f_5(int n_5) { const int k_5 = 1; auto l_5 = [&] { k_5 = 2; k_5++; }; }
struct S_6 { int a_6; const int c_6; }; void f_6(const S_6 &s_6, S_6 &t_6) { auto l_6 = [&] { s_6.a_6 = 2; t_6.c_6 = 1; t_6.a_6 = 3; }; }
void f_7(int n_7) { const int a_7[2] = {1, 2}; auto l_7 = [&] { a_7[0] = 2; }; }
void f_8(int n_8) { const int *p_8 = &n_8; auto l_8 = [&p_8] { *p_8 = 2; }; }
struct K_9 { const int *p_9; void g_9() { *p_9 = 1; } void h_9() const { *p_9 = 1; } }; void f_9(K_9 &k_9) { *k_9.p_9 = 2; }
void f_10(const int *&p_10) { *p_10 = 1; }
struct S_11 { int a_11; int v_11[2]; }; struct K_11 { const S_11 *p_11; int b_11; void g_11() { p_11->a_11 = 1;
 (*p_11).a_11 = 2;
 p_11->v_11[1] = 3;
 p_11[0].a_11 = 4;
 *p_11 = S_11(); } };
struct S_12 { int a_12; int v_12[2]; }; struct K_12 { const S_12 &r_12; void g_12() { r_12.a_12 = 1;
 r_12.v_12[0] = 2; } };
struct K_13 { const int *p_13; const int *pa[2]; const int **pp; void g_13() { *p_13 = 1;
 p_13[1] = 2;
 *pa[1] = 3;
 **pp = 4;
 (*p_13)++;
 *p_13 += 3;
 p_13 = 0;
 *this->p_13 = 5; } };
struct K_14 { const int *p_14; void g_14() const { *p_14 = 1;
 p_14 = 0; } };
struct K_15 { int *p_15; void g_15() const { *p_15 = 1;
 p_15[0] = 2;
 p_15 = 0; } };
struct S_16 { int a_16; }; struct K_16 { S_16 *p_16; const S_16 s_16; void g_16() const { p_16->a_16 = 1; }
 void h_16() { s_16.a_16 = 1; } };
struct B_17 { const int *p_17; }; struct K_17 : B_17 { void g_17() { *p_17 = 1; } };
struct S_18 { int a_18; }; void f_18(const S_18 *q_18, const S_18 &r_18) { auto l_18 = [=] { q_18->a_18 = 1; };
 auto m_18 = [&] { q_18->a_18 = 1;
 r_18.a_18 = 2;
 (*q_18).a_18 = 3; }; }
struct K_19 { const int *f_19(); void g_19() { *f_19() = 1; } };
template <class T_20> struct K_20 { const T_20 *p_20; void g_20() { *p_20 = 1; } }; void f_20(K_20<int> k_20) { k_20.g_20(); }
struct K_21 { const char *s_21; K_21(const char *s_21) : s_21(s_21) { this->s_21[0] = 'a';
 *s_21 = 'b'; } };
