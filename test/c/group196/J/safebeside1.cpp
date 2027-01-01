// an error in clang's words and the safe part's on one line (1.6.214)
void g_1(int *); void f_1(int n_1) { auto l_1 = [&] { int *q_1 = new int(3); q_1 = "a"; }; }
void g_2(int *); void f_2(int n_2) { auto l_2 = [&] { int *q_2 = new int(3); q_2 = "a"; delete q_2; }; l_2(); }
void g_3(int *); void f_3(int n_3) { int *q_3 = new int(3); q_3 = "a"; delete q_3; }
void g_4(int *); void f_4(int n_4) { auto l_4 = [&] { int *q_4 = new int(3); zz(q_4); }; }
struct S_5 { int *p_5; void f_5() { p_5 = new int; p_5 = "a"; } };
struct S_6 { int a_6; }; S_6 fr(int); void f_6(S_6 s_6) { auto l_6 = [&] { fr(1) = s_6; }; }
int *g_7(); void f_7(int n_7) { auto l_7 = [&] { int *p_7 = g_7(); delete p_7; delete p_7; p_7 = "a"; }; }
template <class T_8> int *h_8(T_8 t_8) { int *p_8 = new int(t_8); p_8 = "a"; return p_8; } int k_8() { int *q_8 = h_8(3); return *q_8; }
