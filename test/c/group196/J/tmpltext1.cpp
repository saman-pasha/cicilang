// each error of a template's own text that no parameter touches, at the text, once (1.6.214)
template <class T_1> int f_1(T_1 t_1) {
 int x_1 = "a";
 return 0; }
int k_1 = f_1(1);
template <class T_2> int f_2(T_2 t_2) {
 int x_2 = "a";
 x_2 = t_2.m_2;
 return 0; }
int k_2 = f_2(1);
template <class T_3> int f_3(T_3 t_3) {
 int x_3 = "a";
 return 0; }
template int f_3<int>(int);
template <class T_4> struct C_4 { T_4 m_4; int f_4() {
 int x_4 = "a";
 return 0; } };
template struct C_4<int>;
template <class T_5> struct C_5 { T_5 m_5; int f_5() {
 int x_5 = "a";
 return 0; } };
int g_5() { C_5<int> c_5; return c_5.f_5(); }
int z_6 = zz; template <class T_6> int f_6(T_6 t_6) {
 int x_6 = "a";
 return 0; }
int k_6 = f_6(1);
template <class T_7> int f_7(T_7 t_7) {
 int x_7 = "a"; int *y_7 = 3;
 return 0; }
template <class T_8> int f_8(T_8 t_8) {
 int x_8 = "a";
 return 0; }
template <class T_8> int g_8(T_8 t_8) {
 int x_8 = "a";
 return 0; }
int k_8 = f_8(1);
