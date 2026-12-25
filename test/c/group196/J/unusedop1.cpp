// an overloaded comparison whose value is thrown away, a scalar for a class by a cast and by new (1.6.214)
struct S_1 { int a_1; }; struct Ab { virtual void v_1() = 0; void nv(); }; struct De : Ab { void v_1() override; };
void f_1() { auto l_1 = [&](int) {
 S_1 x_1 = 1;
 Ab *ab = new De; ab->nv(1);
 return 0; };
 l_1(1); }
void f_2(int n_2) { new int("a"); new int(n_2); new char('a'); new int(2.5); new int(nullptr); int *p_2 = new int(3); delete p_2; new double(&n_2); }
struct S_3 { int a_3; S_3 *n_3; }; void f_3(int k_3, S_3 s_3) { new S_3; new S_3(); new S_3(s_3); S_3 *p_3 = new S_3{1}; delete p_3; new S_3("a"); new S_3(k_3); }
class K_4 { public: K_4(int); bool operator==(const K_4 &) const; bool operator<(const K_4 &) const; bool operator!=(int); }; bool operator>(const K_4 &, int); struct E_4 { int a_4; bool operator==(const E_4 &) const = default; }; void f_4(K_4 k_4, K_4 j_4) { k_4 == 1; k_4 == j_4; k_4 < j_4; k_4 != 1; k_4 > 2; }
template <class T_5> void f_5(T_5 t_5) { t_5 == t_5; } class K_5 { public: bool operator==(const K_5 &) const; }; void g_5(K_5 k_5) { f_5(k_5); f_5(1); }
