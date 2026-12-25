// a default argument at fault and the calls that take it (1.6.214)
int f_1(int a_1 = zz); int g_1() {
 return f_1(); }
struct S_2 { int f_2(int a_2 = zz); }; int g_2(S_2 *p_2) {
 return p_2->f_2() + f_2(); }
struct S_3 { S_3(int a_3 = zz); }; int g_3() {
 S_3 s_3; S_3 t_3(1); return s_3.k_3; }
int f_4(int a_4 = "x"); int g_4() {
 return f_4(); }
struct S_5 { int f_5(int a_5 = "x"); }; int g_5(S_5 *p_5) {
 return p_5->f_5(); }
int f_6(int a_6, int b_6 = a_6); int g_6() {
 return f_6(1); }
int f_7(int a_7 = 1, int b_7); int g_7() {
 return f_7(1, 2); }
struct S_8 { int m_8; int f_8(int a_8 = m_8); }; int g_8(S_8 *p_8) {
 return p_8->f_8(); }
struct S_9 { typedef int U_9; U_9 f_9(U_9 a_9 = zz + 1); }; int g_9(S_9 *p_9) {
 return p_9->f_9() + p_9->q_9; }
