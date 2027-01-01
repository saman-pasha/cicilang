// a qualified call of another count, with the note of the function
struct A_1 { static int s_1(int); };
int f_1() { return A_1::s_1(); }
struct A_2 { static int s_2(int); };
int f_2() { return A_2::s_2("a"); }
struct A_3 { static int s_3(int a_3); };
int f_3() { return A_3::s_3("a"); }
struct A_4 { static int s_4(int); static int s_4(char *); };
int f_4() { return A_4::s_4(); }
struct A_5 { static int s_5(int);
 int g_5() { return s_5(); } };
struct A_6 { static int s_6(int);
 int g_6() { return A_6::s_6(); } };
struct A_7 { static int s_7(int); }; struct B_7 : A_7 { };
int f_7() { return B_7::s_7(); }
struct A_8 { static int s_8(int); };
int f_8(A_8 a_8) { return a_8.s_8(); }
namespace n_9 { struct A_9 { static int s_9(int); }; }
int f_9() { return n_9::A_9::s_9(); }
template <class T_10> struct A_10 { static int s_10(T_10); };
int f_10() { return A_10<int>::s_10(); }
struct A_11 { static int s_11(int, int = 2); };
int f_11() { return A_11::s_11(1, 2, 3); }
namespace n_12 { int s_12(int); }
int f_12() { return n_12::s_12(); }
