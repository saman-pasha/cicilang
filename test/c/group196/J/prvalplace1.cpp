// a member of a class's value is no place, and its address is none (1.6.214)
struct S_1 { int a_1; S_1 *n_1; int f_1(); }; S_1 fr1(int); S_1 g_1; void f_1() { fr1(1).a_1 = 2; fr1(1).n_1->a_1 = 2; fr1(1).a_1++; S_1().a_1 = 3; ++fr1(1).a_1; fr1(1).a_1 += 1; (g_1 = g_1).a_1 = 1; int &r_1 = fr1(1).a_1; }
struct S_2 { int a_2[2]; struct I_2 { int k_2; } i_2; }; S_2 fr2(int); void f_2() { fr2(1).a_2[0] = 2; fr2(1).i_2.k_2 = 2; fr2(1).i_2 = S_2::I_2(); const int &r_2 = fr2(1).a_2[1]; int *p_2 = &fr2(1).a_2[0]; int *q_2 = &fr2(1).i_2.k_2; }
struct S_3 { int a_3; ~S_3(); S_3(int); }; S_3 fr3(int); void f_3() { fr3(1).a_3 = 2; S_3(3).a_3 = 3; static_cast<S_3 &&>(fr3(1)).a_3 = 1; }
struct S_4 { int &r_4; int a_4; static int s_4; }; S_4 fr4(int); S_4 &rr(); S_4 &&xr(); void f_4() { fr4(1).r_4 = 2; fr4(1).s_4 = 1; rr().a_4 = 1; xr().a_4 = 2; }
