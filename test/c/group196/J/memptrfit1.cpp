// pointers to members of other types and classes, and their objects (1.6.214)
class K_1 { public: int m_1; static int s_1; void f_1(); static void g_1(); }; void h_1() { &K_1::zz; auto p_1 = &K_1::yy; int K_1::*q_1 = &K_1::ww; &K_1::s_1; &K_1::g_1; }
class K_2 { public: int m_2; double d_2; void f_2(); static int s_2; }; struct S_2 { int a_2; } s_2; void h_2(K_2 k_2, K_2 *pk) { int K_2::*mp = &K_2::f_2; int K_2::*m2_2 = &K_2::d_2; int K_2::*m3_2 = &K_2::s_2; void (K_2::*mf)() = &K_2::m_2; void (K_2::*mg)(int) = &K_2::f_2; int K_2::*mq = &K_2::m_2; s_2.*mq = 1; k_2.*mq = "a"; k_2->*mq = 1; pk.*mq = 1; int *p_2 = &K_2::m_2; int *q_2 = &K_2::s_2; }
struct Sm { int a; void m(); int m2(int); }; void fsm(Sm s, Sm *p) {
 &s.m;
 &p->m2;
 void (Sm::*q)() = &s.m; }
