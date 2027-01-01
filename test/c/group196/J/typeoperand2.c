// a stop beside the types that an expression holds (1.6.214)
int f2_1(void) { int g_1(int a_1, unsigned b_1); int (*p_1)(int, int) = 0; return sizeof(int) + (int)2.5 + sizeof(int *) + _Alignof(int) +; }
typedef int T_2; int f2_2(int n_2) { T_2 g_2(int a_2, T_2 b_2); T_2 *h_2(int); T_2 (*p_2)(int) = 0; struct S_2 { int a_2; } s_2; return n_2 +; }
int f2_3(int n_3) { int k_3 = 1 ? (int)n_3 : (unsigned int)n_3; int *p_3 = (int *)&k_3; k_3 = *(int *)p_3 + *(const int *)p_3; return k_3 +; }
