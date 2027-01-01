extern "C" int printf(const char *, ...);
 int main_1() { int q_1 = 3; auto l_1 = [=]() { return [&, q_1]() { return 2; }(); }; printf("%d\n", l_1()); return 0; }
 int main_2() { int q_2 = 3; auto l_2 = [=]() mutable { return [&q_2]() { return 2; }(); }; printf("%d %d\n", l_2(), (int)sizeof(l_2)); return 0; }
 int main_3() { int q_3 = 3; auto l_3 = [&]() { return [q_3]() { return 2; }(); }; printf("%d %d\n", l_3(), (int)sizeof(l_3)); return 0; }
 int main_4() { int q_4 = 3, r_4 = 4; auto l_4 = [=]() { return [z_4 = q_4]() { return 2; }() + [r_4] { return 1; }(); }; printf("%d %d\n", l_4(), (int)sizeof(l_4)); return 0; }
 struct S_5 { int m_5 = 5; int f_5(int q_5) const { auto l_5 = [=]() mutable { int t_5([&, q_5]() mutable { return 2; }()); return m_5 + t_5; }; return l_5(); } }; int main_5() { printf("%d\n", S_5().f_5(1)); return 0; }
 int main_6() { int q_6 = 3; auto l_6 = [=](auto k_6) { return [q_6, k_6] { return k_6; }(); }; printf("%d %d\n", l_6(4), (int)sizeof(l_6)); return 0; }
 template <class... Ts_7> int p_7(Ts_7... ts_7) { auto l_7 = [=] { return [ts_7...] { return 1; }(); }; return l_7() + sizeof(l_7); } int main_7() { printf("%d\n", p_7(1, 2, 3)); return 0; }
struct T_8 { int v_8; T_8(int i_8) : v_8(i_8) {} T_8(const T_8 &o_8) : v_8(o_8.v_8 + 1) {} ~T_8() {} int get_8() const { return v_8; } };
int main_8() { int a_8 = 1; auto f_8 = [a_8](auto p_8) { return [a_8, &p_8, c_8 = T_8(a_8 + 2)](T_8 q_8) mutable { return q_8.get_8() + p_8 + c_8.get_8(); }(T_8(p_8)); }; printf("%d\n", f_8(3)); return 0; }
struct T_9 { int v_9; T_9(int i_9) : v_9(i_9) {} T_9(const T_9 &o_9) : v_9(o_9.v_9 + 1) {} ~T_9() {} int get_9() const { return v_9; } };
int main_9() { int a_9 = 1; auto f_9 = [a_9](int p_9) { return [a_9, &p_9, c_9 = T_9(a_9 + 2)](T_9 q_9) mutable { return q_9.get_9() + p_9 + c_9.get_9(); }(T_9(p_9)); }; printf("%d\n", f_9(3)); return 0; }
struct T_10 { int v_10; T_10(int i_10) : v_10(i_10) {} T_10(const T_10 &o_10) : v_10(o_10.v_10 + 1) {} ~T_10() {} int get_10() const { return v_10; } };
int main_10() { int a_10 = 1; auto f_10 = [a_10](auto p_10) { return [c_10 = T_10(a_10 + 2)](T_10 q_10) { return q_10.get_10() + c_10.get_10(); }(T_10(p_10)); }; printf("%d\n", f_10(3)); return 0; }
struct T_11 { int v_11; T_11(int i_11) : v_11(i_11) {} T_11(const T_11 &o_11) : v_11(o_11.v_11 + 1) {} ~T_11() {} int get_11() const { return v_11; } };
int main_11() { int a_11 = 1; auto f_11 = [a_11](auto p_11) { return [c_11 = T_11(a_11 + 2)](int q_11) { return q_11 + c_11.get_11(); }(p_11); }; printf("%d\n", f_11(3)); return 0; }
struct T_12 { int v_12; T_12(int i_12) : v_12(i_12) {} T_12(const T_12 &o_12) : v_12(o_12.v_12 + 1) {} ~T_12() {} int get_12() const { return v_12; } };
int main_12() { int a_12 = 1; auto f_12 = [a_12](auto p_12) { return [a_12](T_12 q_12) { return q_12.get_12() + a_12; }(T_12(p_12)); }; printf("%d\n", f_12(3)); return 0; }
struct T_13 { int v_13; T_13(int i_13) : v_13(i_13) {} T_13(const T_13 &o_13) : v_13(o_13.v_13 + 1) {} ~T_13() {} int get_13() const { return v_13; } };
int main_13() { int a_13 = 1; auto f_13 = [a_13](auto p_13) { int k_13 = [c_13 = T_13(a_13 + 2)](T_13 q_13) { return q_13.get_13() + c_13.get_13(); }(T_13(p_13)); return k_13; }; printf("%d\n", f_13(3)); return 0; }
struct T_14 { int v_14; T_14(int i_14) : v_14(i_14) {} T_14(const T_14 &o_14) : v_14(o_14.v_14 + 1) {} ~T_14() {} int get_14() const { return v_14; } };
template <class P_14> int f_14(int a_14, P_14 p_14) { return [c_14 = T_14(a_14 + 2)](T_14 q_14) { return q_14.get_14() + c_14.get_14(); }(T_14(p_14)); } int main_14() { printf("%d\n", f_14(1, 3)); return 0; }
struct T_15 { int v_15; T_15(int i_15) : v_15(i_15) {} T_15(const T_15 &o_15) : v_15(o_15.v_15 + 1) {} ~T_15() {} int get_15() const { return v_15; } };
int main_15() { int a_15 = 1; auto f_15 = [a_15](auto p_15) -> int { return [c_15 = T_15(a_15 + 2)](int q_15) { return q_15 + c_15.get_15(); }(p_15); }; printf("%d\n", f_15(3)); return 0; }
struct T_16 { int v_16; T_16(int i_16) : v_16(i_16) {} T_16(const T_16 &o_16) : v_16(o_16.v_16 + 1) {} ~T_16() {} int get_16() const { return v_16; } };
int main_16() { int a_16 = 1; auto f_16 = [a_16](auto p_16) { return [c_16 = T_16(a_16 + 2)](int q_16) -> int { return q_16 + c_16.get_16(); }(p_16); }; printf("%d\n", f_16(3)); return 0; }
struct T_17 { int v_17; T_17(int i_17) : v_17(i_17) {} T_17(const T_17 &o_17) : v_17(o_17.v_17 + 1) {} ~T_17() {} int get_17() const { return v_17; } };
template <class P_17> auto f_17(int a_17, P_17 p_17) { return [c_17 = T_17(a_17 + 2)](int q_17) { return q_17 + c_17.get_17(); }(p_17); } int main_17() { printf("%d\n", f_17(1, 3)); return 0; }
struct T_18 { int v_18; T_18(int i_18) : v_18(i_18) {} T_18(const T_18 &o_18) : v_18(o_18.v_18 + 1) {} ~T_18() {} int get_18() const { return v_18; } };
auto f_18(int a_18, int p_18) { return [c_18 = T_18(a_18 + 2)](int q_18) { return q_18 + c_18.get_18(); }(p_18); } int main_18() { printf("%d\n", f_18(1, 3)); return 0; }
struct T_19 { int v_19; T_19(int i_19) : v_19(i_19) {} T_19(const T_19 &o_19) : v_19(o_19.v_19 + 1) {} int get_19() const { return v_19; } };
int main_19() { int a_19 = 1; auto f_19 = [a_19](auto p_19) { return [c_19 = T_19(a_19 + 2)](int q_19) { return q_19 + c_19.get_19(); }(p_19); }; printf("%d\n", f_19(3)); return 0; }
struct T_20 { int v_20; T_20(int i_20) : v_20(i_20) {} T_20(const T_20 &o_20) : v_20(o_20.v_20 + 1) {} ~T_20() {} int get_20() const { return v_20; } };
int main_20() { int a_20 = 1; T_20 t_20(5); auto f_20 = [t_20](auto p_20) { return [t_20](int q_20) { return q_20 + t_20.get_20(); }(p_20); }; printf("%d\n", f_20(3)); return 0; }
struct T_21 { int v_21; T_21(int i_21) : v_21(i_21) {} T_21(const T_21 &o_21) : v_21(o_21.v_21 + 1) {} ~T_21() {} int get_21() const { return v_21; } };
int main_21() { auto f_21 = [](auto p_21) { return [c_21 = T_21(2)](int q_21) { return q_21 + c_21.get_21(); }(p_21); }; printf("%d\n", f_21(3)); return 0; }
struct T_22 { int v_22; T_22(int i_22) : v_22(i_22) {} T_22(const T_22 &o_22) : v_22(o_22.v_22 + 1) {} ~T_22() {} int get_22() const { return v_22; } };
int main_22() { auto f_22 = [](auto p_22) { return [c_22 = T_22(2)](int q_22) { return q_22 + c_22.get_22(); }(p_22) + 1; }; printf("%d\n", f_22(3)); return 0; }
int main() { printf("1: "); printf("= %d\n", main_1()); printf("2: "); printf("= %d\n", main_2()); printf("3: "); printf("= %d\n", main_3()); printf("4: "); printf("= %d\n", main_4()); printf("5: "); printf("= %d\n", main_5()); printf("6: "); printf("= %d\n", main_6()); printf("7: "); printf("= %d\n", main_7()); printf("8: "); printf("= %d\n", main_8()); printf("9: "); printf("= %d\n", main_9()); printf("10: "); printf("= %d\n", main_10()); printf("11: "); printf("= %d\n", main_11()); printf("12: "); printf("= %d\n", main_12()); printf("13: "); printf("= %d\n", main_13()); printf("14: "); printf("= %d\n", main_14()); printf("15: "); printf("= %d\n", main_15()); printf("16: "); printf("= %d\n", main_16()); printf("17: "); printf("= %d\n", main_17()); printf("18: "); printf("= %d\n", main_18()); printf("19: "); printf("= %d\n", main_19()); printf("20: "); printf("= %d\n", main_20()); printf("21: "); printf("= %d\n", main_21()); printf("22: "); printf("= %d\n", main_22()); return 0; }
