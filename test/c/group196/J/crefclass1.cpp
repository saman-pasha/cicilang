// a class's value for a reference to a scalar (1.6.214)
struct S_1 { int a_1; } s_1; void f_1() { const int &r_1 = s_1; }
void g_1() { const int &q_1 = S_1(); const double &d_1 = s_1; int &&x_1 = s_1; const char *const &z_1 = s_1; }
class K_2 { int m_2; public: K_2(int); } k_2(1); void f_2() { const int &r_2 = k_2; } void g_2(const int &); void h_2() { g_2(k_2); }
struct S_3 { int a_3; } s_3; struct A_3 { const int &r_3; A_3() : r_3(s_3) { } }; struct B_3 { const int &r_3 = s_3; }; void g_3(const int &r_3 = s_3); const int &h_3() { return s_3; }
