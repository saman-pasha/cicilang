// a scalar cast to a class by each cast, of a member and a capture too (1.6.214)
struct S_1 { int a_1; }; void f_1(int n_1) { S_1 s_1 = (S_1)n_1; }
struct S_2 { int a_2; }; void f_2(int n_2) { S_2 s_2 = static_cast<S_2>(n_2); }
struct S_3 { int a_3; }; void f_3(int n_3) { (S_3)2.5; (S_3)"a"; }
class K_4 { public: K_4(int, int); }; void f_4(int n_4) { (K_4)n_4; static_cast<K_4>(n_4); }
struct S_5 { int a_5; }; void f_5(int n_5) { auto l_5 = [&] { S_5 s_5 = (S_5)n_5; }; }
class K_6 { public: K_6(const char *); }; void f_6(int n_6) { (K_6)n_6; static_cast<K_6>(n_6); (K_6)"a"; }
struct S_7 { int a_7; }; template <class T_7> void f_7(T_7 n_7) { S_7 s_7 = (S_7)n_7; } void g_7() { f_7(1); }
struct S_8 { int a_8; }; struct Q_8 { int n_8; void g_8() { S_8 s_8 = (S_8)n_8; } };
