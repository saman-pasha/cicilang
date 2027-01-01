// a typedef of a name that names no type (1.6.214)
typedef Unk T_1;
T_1 y_1;
int g_1(T_1 *p_1) {
 return y_1 + p_1->a_1; }
void f_2(int n_2) {
 typedef Unk T_2;
 T_2 y_2;
 y_2 = zz; }
typedef Unk *T_3;
T_3 y_3;
int g_3(T_3 p_3) {
 return *y_3 + p_3->a_3; }
typedef Unk T_4;
struct S_4 { T_4 a_4; Unk b_4; T_4 *c_4; };
int g_4(struct S_4 *p_4) {
 return p_4->a_4 + p_4->b_4 + p_4->c_4->q_4; }
typedef struct S_5 { Unk a_5; int b_5; } T_5;
T_5 y_5;
int g_5(T_5 *p_5) {
 return y_5.a_5 + p_5->b_5 + p_5->q_5; }
