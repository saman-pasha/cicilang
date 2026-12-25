// locals declared again in C: a static one's, an enumeration's, a label's (1.6.214)
void f_1(int t_1) {
 static int s_1;
 int s_1;
 static int u_1;
 double u_1;
 static int v_1;
 static int v_1;
 int w_1;
 static int w_1; }
void f_2(int t_2) {
 goto m_2;
 int a_2 = "x";
 a_2 = "y";
 break; }
enum E_3 { A_3 };
void k_3(enum E_3 x_3) {
 int x_3; enum E_3 y_3;
 int y_3; unsigned z_3;
 enum E_3 z_3; }
void f_4(int t_4) {
 int w_4;
 int w_4;
 double w_4;
 switch (t_4) { case 1:; int a_4;
 case 2:; int a_4; } }
