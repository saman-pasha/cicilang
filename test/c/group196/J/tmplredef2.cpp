// names that a template's text declares again, over its instances, and a jump into a scope there (1.6.214)
template <class T_1> void f_1(T_1 t_1) {
 goto l_1;
 int x_1 = 1;
 l_1: x_1++;
 break;
 goto m_1;
 T_1 w_1;
 double w_1;
 continue;
 goto n_1; }
template <class T_2> void f_2(T_2 t_2) {
 goto l_2;
 int x_2 = 1;
 l_2: x_2++; }
int R_2() { f_2(1); f_2('c'); return 0; }
template <class T_3> struct M_3 { T_3 a_3; M_3(int a_3) {
 char b_3; } ~M_3() {
 M_3 a_3;
 int a_3; } };
int R_3() { M_3<int> m_3(1); return 0; }
template <class T_4> struct M_4 { T_4 a_4; M_4(int a_4) {
 char b_4; } ~M_4() {
 M_4 a_4;
 } };
int R_4() { M_4<int> m_4(1); return 0; }
template <class T_5> void f_5(T_5 t_5) {
 T_5 a_5[3];
 for (auto x_5 : a_5) {
 int x_5; } }
void g_5() { int a_5[3]; for (int x_5 : a_5) {
 int x_5; } for (int x_5 : a_5) { { int x_5; } } }
template <class T_6, class U_6> bool f_6(T_6 *a_6, U_6 b_6) {
 U_6 *a_6 = 0;
 T_6 b_6 = 1;
 auto c_6 = b_6, *d_6 = a_6; int d_6; return a_6 == d_6; }
template <class T_7> void f_7() {
 T_7 a_7, b_7, c_7;
 { T_7 a_7, a_7; }
 int c_7, b_7; }
template <class T_8> T_8 f_8(T_8 n_8) {
 if (n_8) { int n_8; } else { int n_8; }
 while (n_8) { int n_8; }
 do { int n_8; } while (n_8);
 switch (int n_8 = 3) { case 3: { int n_8; } }
 return n_8; }
int a_8 = f_8(2);
template <class T_9> T_9 f_9(T_9 n_9) {
 extern int e_9; extern int e_9; static T_9 s_9; { static T_9 s_9; } using I_9 = int; { using I_9 = T_9; I_9 n_9; } typedef T_9 J_9; typedef T_9 J_9;
 return n_9; }
int a_9 = f_9(2);
struct A_10 { int v_10; template <class T_10> A_10(T_10 v_10) : v_10(v_10) { int w_10; { T_10 w_10; } } template <class T_10> void m_10(T_10 v_10) { int x_10 = v_10; { T_10 x_10 = v_10; } auto l_10 = [v_10](T_10 w_10) { T_10 x_10 = v_10 + w_10; return x_10; }; l_10(x_10); } };
int R_10() { A_10 a_10(3); a_10.m_10(2); return 0; }
template <class T_11> void f_11(T_11 t_11) {
 goto n_11; }
int R_11() { f_11(1); f_11('c'); return 0; }
template <class T_12> void f_12(T_12 t_12) {
 break; }
int R_12() { f_12(1); f_12('c'); return 0; }
template <class T_13> void f_13(T_13 *a_13, T_13 b_13) {
 auto c_13 = b_13, *d_13 = &b_13;
 auto *e_13 = a_13; const auto *g_13 = &a_13; auto &h_13 = b_13; }
int R_13() { int x_13 = 1; f_13(&x_13, 2); return 0; }
