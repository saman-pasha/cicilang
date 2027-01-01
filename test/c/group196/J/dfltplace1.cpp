// default arguments where none may stand, each parameter that lacks one, in a lambda and in a block, an operator's, a friend's (1.6.214)
struct S1_1 { void f1_1(int a_1 = 1, int b_1);
  S1_1(int a_1 = 1, int b_1);
  static void s1_1(int a_1, int b_1 = 2, int c_1);
  int operator()(int a_1 = 1, int b_1); };
void g1_2(int a_2 = 1, int b_2);
 namespace n1_2 { void g2_2(int a_2 = 1, int); }
 template <class T_2> void g3_2(T_2 a_2 = 1, int b_2);
void g1_3(int a_3 = 1, int b_3, int c_3 = 3, int d_3);
 void g1_3(int, int = 2);
 void r_3() { auto l1_3 = [](int a_3 = 1, int b_3) { };
  void g4_3(int a_3 = 1, int b_3); }
void (*p1_4)(int a_4 = 1);
 typedef void t1_4(int a_4 = 1);
 void g5_4(void (*q_4)(int a_4 = 1));
 void g6_4(int a_4 = 1) { }
 void g6_4(int a_4 = 1);
