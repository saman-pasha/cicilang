// an array beside a floating value by its own type, a global that a void call gives, a member's incomplete type (1.6.214)
struct S_1 { int a_1; }; struct S_1 a1_1[3]; void k_1(struct S_1 b2_1[3]) { int x_1 = a1_1; int y_1 = b2_1; int z_1 = a1_1[1]; int w_1 = b2_1[0]; a1_1 + 1.5; a1_1 = 0; }
struct B_2 { struct A_2 a_2; };
struct A_2 { int k_2; };
struct S_3 { struct T2_3 n_3; int v_3; };
int g_3(struct S_3 *p_3) { return p_3->n_3.v_3; }
int a1_4[3]; char b1_4[2][2]; void k_4(int b2_4[3]) { a1_4 + 1.5; a1_4 - 1.5; b2_4 + 1.5; 1.5 + a1_4; b1_4 * 2; a1_4 * a1_4; a1_4 % 1; a1_4 & b2_4; -a1_4; ~a1_4; a1_4 == 1.5; a1_4 < b2_4; a1_4 + b2_4; }
namespace n1_5 { struct B_5 { struct A_5 a_5; struct A_5 *b_5; }; }
void v1_6(int);
int z_6 = v1_6(3);
struct S_6 { int m_6 = v1_6(2); static int k_6; };
int S_6::k_6 = v1_6(1);
int *p_6 = v1_6(2);
int a_6[2] = {v1_6(1)};
