// a declaration where a statement, a for's condition, its step or its second declarator stands (1.6.214)
void f_1(void) { if (1) int y_1 = 2; }
void f_2(void) { if (1) ; else int y_2 = 2;
 int z_2 = "a"; }
void f_3(void) { while (1) int y_3 = 2; }
void f_4(void) { for (;;) int y_4; }
void f_5(void) { do int y_5; while (1); }
struct S_6; void f_6(void) { if (1) struct S_6 *y_6; }
int g_6(void) { return zz; }
typedef int T_7; void f_7(void) { if (1) T_7 y_7 = 2; }
void f_8(int x_8) { switch (x_8) int y_8; }
void f_9(int n_9) {
 for (int i_9 = 0; int j_9 = 1; i_9++) j_9 = 1; n_9 = zz; }
