// a string literal for a pointer to char, clang++'s default warning, at each site, and an overload that wants none (1.6.214)
void f_1(char *str) { char *x_1 = "abc"; const char *y_1 = "a"; char *z_1 = 0; z_1 = "b"; str = "c"; }
char *g_2 = "abc";
struct S_2 { char *p_2; };
S_2 s_2 = {"a"};
void h_2(char *);
void f_2() {
 h_2("a");
 char *a_2[] = {"x", "y"};
 char *x_2 = (char *)"a";
 S_2 t_2 = {"q"}; S_2 u_2{"r"}; }
typedef char *str; str g_3 = "abc"; char *f_3() { return "a"; } char *h_3(int n_3) { return n_3 ? "a" : 0; } static char *q_3 = "z"; char *w_3 = ("p"); char *v_3 = {"p"};
template <class T_4> char *f_4(T_4 t_4) { char *x_4 = "a"; return x_4; } int k_4 = f_4(1) != f_4(2.0); template <class T_4> void g_4(T_4 *t_4); void h_4() { g_4("a"); }
void f_5(char *, int); void f_5(const char *, long); void g_5() { f_5("a", 1); f_5("a", 1L_5); } char arr[] = "a"; char *p_5 = arr; extern "C" void hh(char *); void k_5() { hh("a"); }
struct S_6 { static char *p_6; char *q_6; void m_6(char *); }; char *S_6::p_6 = "a"; void f_6(S_6 &s_6) { s_6.q_6 = "b"; s_6.m_6("c"); S_6::p_6 = "d"; auto l_6 = [](char *z_6) { return 1; }; l_6("e"); }
