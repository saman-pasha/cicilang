extern "C" int printf(const char *, ...);
namespace a_1 { struct S_1 {}; int f_1(int) { return 1; } int f_1(double) { return 2; } }
namespace b_1 { int f_1(const a_1::S_1 &) { return 3; } int r_1() { int (*p_1)(const a_1::S_1 &) = f_1; return p_1(a_1::S_1()); } int f_1(long) { return 4; } template <class T_1> int ap_1(int (*g_1)(T_1), T_1 x_1) { return g_1(x_1); } }
int f_1(long) { return 5; }
int main_1() { int (*p_1)(long) = f_1; int (*q_1)(long) = b_1::f_1; int (*r_1)(double) = a_1::f_1; auto s_1 = ::f_1; printf("%d %d %d %d %d %d\n", p_1(1), q_1(1), r_1(1), s_1(1), b_1::r_1(), b_1::ap_1(f_1, 1L)); return 0; }
int f_1(char) { return 6; }
namespace b_2 { int f_2(int) { return 3; } }
namespace b_2 { template <class F_2> int call_2(F_2 g_2) { return g_2(1); } int r_2() { return call_2(f_2); } int r2_2() { return call_2(&f_2); } }
namespace b_2 { int f_2(long) { return 4; } }
int main_2() { return b_2::r_2() * 10 + b_2::r2_2(); }
namespace a_3 { struct S_3 {}; int h_3(S_3) { return 2; } } namespace b_3 { int h_3(long, int); }
namespace d_3 { template <class T_3> auto tr_3(const T_3 &x_3, int) -> decltype(h_3(x_3)) { return h_3(x_3); } template <class T_3> int tr_3(const T_3 &, ...) { return -1; } }
int main_3() { return d_3::tr_3(1, 0) == -1 && d_3::tr_3(a_3::S_3(), 0) == 2 ? 0 : 1; }
namespace a_4 { struct S_4 {}; int h_4(S_4) { return 2; } } namespace b_4 { int h_4(long, int); }
namespace d_4 { int h_4(const char *); template <class T_4> auto tr_4(const T_4 &x_4, int) -> decltype(h_4(x_4)) { return h_4(x_4); } template <class T_4> int tr_4(const T_4 &, ...) { return -1; } }
int main_4() { return d_4::tr_4(1, 0) == -1 && d_4::tr_4(a_4::S_4(), 0) == 2 ? 0 : 1; }
namespace a_5 { struct S_5 {}; } namespace d_5 { template <class Q_5> int h_5(Q_5) { return 1; } }
template <class Q_5> auto tr2_5(const Q_5 &x_5, int) -> decltype(h_5(x_5)) { return h_5(x_5); }
template <class Q_5> int tr2_5(const Q_5 &, ...) { return -1; }
int main_5() { printf("%d %d\n", tr2_5(a_5::S_5(), 0), tr2_5(1, 0)); return 0; }
namespace a_6 { struct S_6 {}; } namespace d_6 { template <class Q_6> int h_6(Q_6) { return 1; } } namespace b_6 { int h_6(a_6::S_6 *); }
template <class Q_6> auto tr2_6(const Q_6 &x_6, int) -> decltype(h_6(x_6)) { return h_6(x_6); }
template <class Q_6> int tr2_6(const Q_6 &, ...) { return -1; }
int main_6() { printf("%d %d\n", tr2_6(a_6::S_6(), 0), tr2_6(1, 0)); return 0; }
int main() { printf("1: "); printf("= %d\n", main_1()); printf("2: "); printf("= %d\n", main_2()); printf("3: "); printf("= %d\n", main_3()); printf("4: "); printf("= %d\n", main_4()); printf("5: "); printf("= %d\n", main_5()); printf("6: "); printf("= %d\n", main_6()); return 0; }
