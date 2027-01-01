// what a pointer to void points to, a scalar cast to a struct, a new of a struct and of a scalar, a member function's address through an object (1.6.214)
void f_1(void *v_1, const void *c_1, int n_1) {
 v_1[0];
 int k_1 = v_1[n_1];
 &v_1[1];
 c_1 + 1;
 v_1 - c_1;
 v_1 += n_1;
 v_1 < c_1;
 *c_1 = 2; }
class K_2 { public: int m_2; void f_2(); void f2_2(int); static void g_2(); } k_2; void h_2(K_2 *p_2) { &k_2.f_2; &p_2->f_2; k_2.f_2; auto q_2 = &k_2.g_2; void (*z_2)() = &k_2.g_2; p_2->f2_2; &k_2.m_2; }
struct S_3 { int a_3; S_3 *n_3; }; void f_3(int k_3, S_3 s_3) { new S_3; new S_3(); new S_3(s_3); S_3 *p_3 = new S_3{1}; delete p_3; new S_3("a"); new S_3(k_3); }
template <class T_4> void f_4(T_4 t_4) { t_4 == t_4; } class K_4 { public: bool operator==(const K_4 &) const; }; void g_4(K_4 k_4) { f_4(k_4); f_4(1); }
