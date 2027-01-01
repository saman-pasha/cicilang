extern "C" int printf(const char *, ...);
namespace a_1 { struct S_1 { friend int f_1(const S_1 &) { return 1; } int m_1() { return f_1(*this); } }; }
namespace b_1 { int f_1(int) { return 2; } }
int main_1() { a_1::S_1 s_1; return f_1(s_1) * 10 + s_1.m_1(); }
namespace a_2 { struct S_2 { friend int f_2(const S_2 &) { return 1; } int m_2() { return f_2(*this); } }; int f_2(long) { return 3; } }
namespace b_2 { int f_2(int) { return 2; } }
int main_2() { a_2::S_2 s_2; return f_2(s_2) * 10 + s_2.m_2() + a_2::f_2(1) * 100; }
namespace a_3 { inline int f_3(int) { return 1; } namespace b_3 { inline int g_3(long x_3) { return f_3(1) * 10 + (int)x_3; } inline int f_3(long) { return 2; } inline int h_3() { return f_3(1); } } inline int k_3() { return f_3(1); } }
namespace c_3 { inline int f_3(int) { return 3; } inline int k_3() { return f_3(1); } namespace d_3 { using namespace a_3::b_3; inline int k_3() { return f_3(1); } } } inline int f_3(double) { return 4; }
using c_3::f_3; inline int k_3() { return f_3(1) * 10 + f_3(1.5); }
int main_3() { printf("%d %d %d %d %d %d %d %d\n", a_3::b_3::g_3(5), a_3::b_3::h_3(), a_3::k_3(), c_3::k_3(), c_3::d_3::k_3(), k_3(), a_3::f_3(1), ::f_3(1.5)); { using a_3::f_3; printf("%d ", f_3(1.5)); { using namespace c_3; printf("%d ", f_3(1.5)); } using a_3::b_3::f_3; printf("%d %d\n", f_3(1), f_3(1L)); } return 0; }
namespace c_4 { struct U_4 { friend int f_4(const U_4 &) { return 2; } }; inline U_4 u_4; inline int f_4(::c_4::U_4) { return 7; } } namespace d_4 { inline int f_4(long) { return 5; } } 
namespace a_4 { using ::c_4::f_4; inline void r_4() { printf("%d ", ::a_4::f_4(::c_4::u_4)); printf("%d\n", ::c_4::f_4(c_4::u_4)); } }
int main_4() { a_4::r_4();  return 0; }
namespace c_5 { struct U_5 { friend int f_5(const U_5 &) { return 2; } }; inline U_5 u_5; inline int f_5(::c_5::U_5) { return 7; } } namespace d_5 { inline int f_5(long) { return 5; } } 
int main_5() { printf("%d\n", ::c_5::f_5(c_5::u_5));  return 0; }
namespace a_6 { struct S_6 { friend int f_6(const S_6 &) { return 1; } }; int f_6(S_6 &&) { return 2; } } namespace b_6 { int f_6(a_6::S_6 &) { return 3; } int f_6(int) { return 4; } } int f_6(a_6::S_6 *) { return 5; }
namespace c_6 { using b_6::f_6; int r_6() { a_6::S_6 s_6; return f_6(s_6) * 100 + f_6(a_6::S_6()) * 10 + f_6(1); } } namespace d_6 { using a_6::f_6; using ::f_6; int r_6() { a_6::S_6 s_6; return f_6(s_6) * 100 + f_6(&s_6) * 10 + f_6(a_6::S_6()); } }
int main_6() { a_6::S_6 s_6; printf("%d %d %d %d\n", c_6::r_6(), d_6::r_6(), f_6(s_6), f_6(&s_6)); { using b_6::f_6; printf("%d %d\n", f_6(s_6), f_6(a_6::S_6())); }  return 0; }
namespace a_7 { int h_7(long) { return 4; } } namespace b_7 { int h_7(const long &, int) { return 6; } }
int h_7(char) { return 7; } using namespace a_7; namespace c_7 { using namespace b_7; using a_7::h_7; int r_7() { int (*p_7)(long) = h_7; return p_7(1); } }
int main_7() { int (*p_7)(long) = h_7; int (*q_7)(char) = h_7; printf("%d %d %d\n", p_7(1), q_7('c'), c_7::r_7()); { using a_7::h_7; using b_7::h_7; int (*r_7)(const long &, int) = h_7; printf("%d\n", r_7(1, 2)); } return 0; }
namespace a_8 { struct S_8 {}; } namespace d_8 { } namespace a_8 { namespace b_8 { int h_8(a_8::S_8) { return 7; } int k_8(int) { return 1; } } namespace { int h_8(long) { return 9; } } using namespace ::d_8; }
namespace d_8 { using namespace ::a_8::b_8; int w_8() { return h_8(a_8::S_8()); } } namespace e_8 { using namespace d_8; using namespace a_8; int k_8(char) { return 2; } }
int main_8() { printf("%d %d %d %d %d\n", a_8::h_8(a_8::S_8()), a_8::h_8(1L), d_8::h_8(a_8::S_8()), e_8::k_8('c'), e_8::h_8(a_8::S_8())); return 0; }
int main() { printf("1: "); printf("= %d\n", main_1()); printf("2: "); printf("= %d\n", main_2()); printf("3: "); printf("= %d\n", main_3()); printf("4: "); printf("= %d\n", main_4()); printf("5: "); printf("= %d\n", main_5()); printf("6: "); printf("= %d\n", main_6()); printf("7: "); printf("= %d\n", main_7()); printf("8: "); printf("= %d\n", main_8()); return 0; }
