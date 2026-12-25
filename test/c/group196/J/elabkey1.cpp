// a class by its elaborated name where its object's declaration writes the key, and a typedef's name in a conversion's words (1.6.214)
struct S_1 { int a_1; } s_1; S_1 t_1;
int k_1 = s_1; int k2_1 = t_1;
void f_1() { int *p_1 = s_1; p_1 = t_1; p_1 = s_1; s_1 = 3; t_1 = 3; }
struct S_2 { int a_2; } s_2, *ps, as[2];
int k_2 = ps; int k2_2 = as; int k3_2 = as[0]; int k4_2 = *ps;
class C_3 { public: int a_3; } s_3; int k_3 = s_3; void g_3(int); void h_3() { g_3(s_3); s_3.b_3; s_3 + 1; }
union U_4 { int a_4; } s_4; int k_4 = s_4; void g_4(int); void h_4() { g_4(s_4); s_4.b_4; s_4 + 1; }
int f_5(int x_5) { struct L_5 { int a_5; } l_5; L_5 m_5; switch (x_5) { case l_5: ; case m_5: ; } return l_5; }
int f_6(int x_6) { struct L_6 { int a_6; } l_6; L_6 m_6; if (l_6) x_6 = m_6; x_6 = l_6; int *q_6 = l_6; return m_6; }
typedef struct S_7 { int a_7; } T_7; T_7 s_7; S_7 u_7; int k_7 = s_7; int k2_7 = u_7;
struct O_8 { struct I_8 { int a_8; } i_8; I_8 j_8; } o_8; int k_8 = o_8.i_8; int k2_8 = o_8.j_8;
int f_9(int x_9) { switch (x_9) { case "a": break; case &x_9: ; case (char *)0: break; } return 0; }
const struct S_10 { int a_10; } s_10 = { 1 }; int k_10 = s_10; static struct S2_10 { int a_10; } s2_10; int k2_10 = s2_10;
struct S_11 { int a_11; S_11(int); } s_11(1); int k_11 = s_11; S_11 t_11(2); int k2_11 = t_11;
struct S_12 { int a_12; } s_12; void g_12(struct S_12 *p_12, S_12 *q_12, struct S_12 &r_12, S_12 &t_12); void f_12() { int k_12 = &s_12; g_12(1, 2, 3, 4); int *p_12 = &s_12; struct S_12 *q_12 = 1; S_12 *q2_12 = 1; int k3_12 = q_12; int k4_12 = q2_12; }
struct S_13 { int a_13; }; struct S_13 f_13(); struct S_13 *g_13(); S_13 h_13(); void z_13(int); void k_13() { int a_13 = f_13(); int b_13 = g_13(); int c_13 = h_13(); z_13(f_13()); z_13(g_13()); z_13(*g_13()); f_13() + 1; g_13() * 2; }
class C_14 { int m_14; public: class D_14 *d_14; C_14 *c_14; }; class D_14 { int q_14; }; void k_14(C_14 a_14) { int x_14 = a_14.d_14; int y_14 = a_14.c_14; }
struct S_15 { int a_15; }; void k_15(const struct S_15 s_15, volatile struct S_15 t_15, const S_15 &u_15) { int x_15 = s_15; x_15 = t_15; x_15 = u_15; }
struct S_16 { int a_16; }; struct S_16 az[3]; void k_16(struct S_16 bs[3]) { int x_16 = az; int y_16 = bs; int z_16 = az[1]; int w_16 = bs[0]; az + 1.5; az = 0; }
union U_17 { int a_17; } u_17, *p_17; void k_17() { int x_17 = u_17; int y_17 = p_17; int z_17 = *p_17; x_17 = u_17.b_17; u_17 == 1; if (u_17) ; }
struct S_18 { int a_18; }; struct Q_18 { int z_18; } q_18; void k_18() { struct S_18 s_18; s_18 = q_18; Q_18 r_18; s_18 = r_18; r_18 = s_18; q_18 = s_18; }
struct S_19 { int a_19; }; struct S_19 s_19; S_19 t_19;
int k_19 = s_19; int k2_19 = t_19;
void f_19() { int *p_19 = s_19; p_19 = t_19; p_19 = s_19; s_19 = 3; t_19 = 3; }
class C_20 { public: int a_20; }; class C_20 s_20; int k_20 = s_20; void g_20(int); void h_20() { g_20(s_20); s_20 + 1; }
struct S_21 { int a_21; }; struct S_21 s_21; void f_21(int x_21) { switch (s_21) { } x_21 = s_21 == 1; x_21 = !s_21; s_21(); s_21[1]; *s_21; ++s_21; delete s_21; }
int f_22(int x_22) { struct L_22 { int a_22; }; struct L_22 l_22; L_22 m_22; if (l_22) x_22 = m_22; x_22 = l_22; int *q_22 = l_22; return m_22; }
struct S_23 { int a_23; S_23(int); }; struct S_23 s_23(1); int k_23 = s_23; S_23 t_23(2); int k2_23 = t_23;
struct O_24 { struct I_24 { int a_24; }; struct I_24 i_24; I_24 j_24; } o_24; int k_24 = o_24.i_24; int k2_24 = o_24.j_24;
struct S_25 { int a_25; } s_25; struct Q_25 { int z_25; }; Q_25 q2_25 = s_25;
struct Q_26 { int z_26; }; struct S_26 { int a_26; operator Q_26() { return {1}; } }; S_26 s_26; Q_26 q_26 = s_26;
struct Q_27 { int z_27; }; struct S_27 : Q_27 { }; S_27 s_27; Q_27 q_27 = s_27; const Q_27 &r_27 = s_27; Q_27 *p_27 = &s_27;
struct S_28 { int a_28; } s_28; void f_28(int x_28) { s_28[1]; }
struct S_29 { int a_29; } s_29; void f_29(int x_29) { x_29 = s_29[1]; }
struct S_30 { int a_30; }; void f_30(int x_30, S_30 s_30) { x_30 = s_30[1]; }
int f_31(int x_31) { switch (x_31) { case (char *)0: break; } return 0; }
int f_32(int x_32) { switch (x_32) { case (char *)1: break; case (int *)2: ; case 3: ; } return zz; }
class S_33 { int a_33; public: void f_33() { int k_33 = this;
 S_33 *p_33 = 1;
 int j_33 = *this; } };
 class S_33 s_33;
 int k_33 = &s_33;
struct S_34 { int a_34; void f_34() { int k_34 = this; int j_34 = *this; } };
 void k_34() { struct S_34 s_34;
 s_34.b_34;
 s_34.f_34(1);
 (&s_34)->c_34;
 auto t_34 = s_34;
 int q_34 = t_34; }
typedef struct { int a_35; } T_35; typedef struct S_35 { int b_35; } U_35; typedef U_35 V_35; T_35 t_35; U_35 u_35; V_35 v_35; void g_35(int); int f_35(int y_35) { int x_35 = t_35; y_35 = u_35; g_35(v_35); if (t_35) ; T_35 *p_35 = &u_35; return u_35; }
