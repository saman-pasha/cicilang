// a C member with an initializer (1.6.214)
struct S_1 { int b_1 = zz; int c_1; };
int g_1(S_1 *p_1) {
 return p_1->b_1 + p_1->d_1; }
struct S_2 { int b_2 = 3; int c_2; };
int g_2(struct S_2 *p_2) {
 return p_2->b_2 + p_2->c_2 + p_2->d_2; }
struct S_3 { int a_3, b_3 = zz, d_3; int c_3; };
int g_3(struct S_3 *p_3) {
 return p_3->b_3 + p_3->c_3 + p_3->d_3; }
struct S_4 { struct { int k_4 = 3; } q_4; int c_4; };
int g_4(struct S_4 *p_4) {
 return p_4->q_4.k_4 + p_4->c_4 + p_4->d_4; }
void f_5(void) { struct S_5 { int b_5 = 3; int c_5; } s_5;
 s_5.b_5 = s_5.d_5; }
struct S_6 { int c_6; int d_6 };
int g_6(struct S_6 *p_6) {
 return p_6->c_6 + p_6->d_6 + p_6->e_6; }
struct S_7 { int c_7 int d_7; };
int g_7(struct S_7 *p_7) {
 return p_7->c_7 + p_7->e_7; }
struct S_8 { int c_8;; int d_8; }
int g_8(struct S_8 *p_8) {
 return p_8->c_8 + p_8->e_8; }
