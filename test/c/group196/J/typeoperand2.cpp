// a stop beside the types that an expression holds (1.6.214)
int f2_1(void) { int g_1(int a_1, unsigned b_1); int (*p_1)(int, int) = 0; return sizeof(int) + (int)2.5 + sizeof(int *) + _Alignof(int) +; }
typedef int T_2; int f2_2(int n_2) { T_2 g_2(int a_2, T_2 b_2); T_2 *h_2(int); T_2 (*p_2)(int) = 0; struct S_2 { int a_2; } s_2; return n_2 +; }
int f2_3(int n_3) { int k_3 = 1 ? (int)n_3 : (unsigned int)n_3; int *p_3 = (int *)&k_3; k_3 = *(int *)p_3 + *(const int *)p_3; return k_3 +; }
int f_4(int n_4) { int *p_4 = new int(3), *q_4 = new int; delete p_4; n_4 = static_cast<int>(2.5) + sizeof(int); try { } catch (int e_4) { } auto m_4 = [&](int) -> int { return 1; }; return n_4 +; }
namespace ns { struct T_5 { int a_5; }; } int f_5(int n_5) { ns::T_5 g_5(int, double); ns::T_5 h_5(ns::T_5, int); auto k_5(int) -> int; return n_5 +; }
struct S_6 { int a_6; S_6(int x_6 = int(3), int y_6 = 2) : a_6(x_6 + int(y_6)) {} operator int() const { return a_6; } int operator()(int k_6, int j_6) { return k_6; } int m_6(int, int) const; }; int f_6(int n_6) { S_6 s_6(int(3), int(4)); return s_6(int(1), 2) +; }
