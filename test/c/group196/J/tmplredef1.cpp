// names that a template's text declares again in one scope, with their types where neither depends, a for's, a lambda's and a handler's scope, and the labels' words at the function's end (1.6.214)
template <class T_1> void f_1(T_1 t_1, int k_1) {
 int w_1; int w_1; }
template <class T_2> void f_2(T_2 t_2, int k_2) {
 int k_2; }
template <class T_3> void f_3(T_3 t_3, int k_3) {
 int w_3; double w_3; }
template <class T_4> void f_4(T_4 t_4, int k_4) {
 T_4 w_4; double w_4; }
template <class T_5> void f_5(T_5 t_5, int k_5) {
 T_5 w_5; T_5 w_5; }
template <class T_6> void f_6(T_6 t_6, int k_6) {
 T_6 *w_6; T_6 w_6[3]; }
template <class T_7> struct M_7 { void f_7(int w_7) { double w_7; } T_7 g_7() { T_7 a_7; T_7 a_7; } };
template <class T_8> void f_8(T_8 t_8, int k_8) {
 int w_8; int w_8; }
void g_8() { f_8(3, 4); }
template <class T_9> void f_9(T_9 t_9, int k_9) {
 T_9 w_9; double w_9; }
void g_9() { f_9(3, 4); }
template <class T_10> void f_10(int k_10) {
 int w_10; int w_10; }
void g_10() { f_10<int>(4); f_10<char>(4); }
template <class T_11> void f_11(T_11 t_11) {
 auto w_11 = t_11; auto w_11 = 3; }
struct A_12 { void f_12() { int w_12; double w_12; } }; void g_12(int a_12) { char a_12; }
template <class T_13> void f_13(T_13 t_13) {
 goto l_13;
 int x_13 = 1;
 l_13: x_13++;
 break;
 goto m_13;
 T_13 w_13;
 double w_13;
 continue;
 goto n_13; }
template <class T_14> void f_14(T_14 t_14) {
 auto g_14 = [](int a_14) {
 int a_14;
 T_14 b_14;
 char b_14; };
 for (int i_14 = 0; i_14 < 3; i_14++) {
 double i_14;
 int j_14;
 T_14 j_14; } }
template <class T_15> void f_15(T_15 t_15) {
 { int w_15; } { T_15 w_15; } for (T_15 i_15 = 0; i_15 < 3; i_15++) { T_15 w_15; { T_15 i_15; } } for (int i_15 = 0; ; ) { int w_15; } T_15 w_15; auto l_15 = [](T_15 w_15) { return w_15; }; }
template <class T_16> void f_16(T_16 t_16) {
 int q_16();
 T_16 r_16();
 double z_16(); }
void f_17() {
 int q_17();
 double z_17(); }
template <class T_18> void f_18(T_18 t_18) {
 typedef T_18 U_18;
 typedef int V_18;
 U_18 a_18;
 int a_18;
 V_18 b_18;
 int b_18;
 V_18 c_18;
 long c_18; }
int R_18() { f_18(1); f_18('a'); }
template <class T_19> void f_19(T_19 t_19) {
 static T_19 s_19;
 T_19 s_19;
 const int k_19 = 2;
 int k_19;
 int *p_19;
 int p_19[4]; }
template <class T_20> void f_20(T_20 t_20) {
 struct Q_20 { int a_20; };
 Q_20 w_20;
 Q_20 w_20;
 int w_20;
 enum E_20 { A_20 };
 E_20 e_20;
 int e_20; }
template <class T_21> void f_21(T_21 t_21) {
 auto w_21 = 3;
 double w_21;
 auto v_21 = 3;
 auto v_21 = 4; }
void f_22() {
 auto w_22 = 3;
 double w_22;
 auto v_22 = 3;
 auto v_22 = 4; }
template <class T_23> void f_23(T_23 t_23) {
 switch (t_23) { case 1: int a_23; case 2: T_23 a_23; break; }
 try { T_23 e_23; } catch (int e_23) { T_23 e_23; } }
template <int N_24> int f_24() {
 int a_24[N_24];
 int a_24[N_24];
 int b_24[3];
 int b_24[N_24];
 return 0; }
int k_24 = f_24<3>();
template <class T_25> void f_25(T_25 t_25) {
 if (int a_25 = 3) {
 T_25 a_25; } else {
 int a_25; }
 while (T_25 b_25 = t_25) {
 int b_25; }
 if (T_25 c_25 = t_25; c_25) {
 T_25 c_25; } }
template <class T_26> T_26 g_26(T_26 x_26) {
 T_26 x_26;
 return x_26; }
int a_26 = g_26(3);
char b_26 = g_26('c');
template <class T_27> struct S_27 { template <class U_27> void h_27(U_27 u_27, T_27 v_27) {
 T_27 u_27;
 U_27 v_27; } static int s_27(T_27 k_27) {
 int k_27 = 3;
 return k_27; } };
struct P_28 { template <class U_28> void h_28(U_28 u_28) {
 int u_28;
 int w_28;
 float w_28; } };
void k_28() { P_28 p_28; p_28.h_28(3); }
template <class T_29> struct S_29 { void m_29(); };
template <class T_29> void S_29<T_29>::m_29() {
 int a_29;
 T_29 a_29;
 int b_29;
 char b_29; }
template struct S_29<int>;
namespace n_30 { template <class T_30> void f_30(T_30 t_30) {
 T_30 t_30;
 } }
void g_30() { n_30::f_30(2); }
