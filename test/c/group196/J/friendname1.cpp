// a friend's name is in no scope: a call, a value and a type of it, in its class and out of it; and a friend that an argument's class gives (1.6.214)
struct F1_1 { friend void f1_1(int); void g_1() { f1_1(2); } };
struct F1_2 { friend void f1_2(int); }; struct F2_2 { void g_2() { f1_2(2);
  int z_2 = f1_2; } };
struct F1_3 { friend void f1_3(int) { } void g_3() { f1_3(2);
  int z_3 = f1_3; } };
struct F1_4 { friend void f1_4(int); void g_4() { f1_4(2); } };
 void f1_4(int) { }
struct F1_5 { friend void f1_5(F1_5); void g_5() { f1_5(*this);
  auto z_5 = &f1_5; } };
void f1_6(int); struct F1_6 { friend void f1_6(int); void g_6() { f1_6(2); int z_6 = sizeof(f1_6(3)); void (*p_6)(int) = f1_6; } };
struct F1_7 { friend int f1_7(int); friend struct G1_7; };
 int z_7 = f1_7(3);
 G1_7 *g_7;
 struct G1_7 { int k_7; }; G1_7 h_7;
struct F1_8 { friend int f1_8(int); friend struct G1_8; };
 int z_8 = f1_8(3);
 G1_8 *g_8;
 struct G1_8 { int k_8; }; G1_8 h_8;
class L1_9; class I1_9; class L1_9 { friend class I1_9; friend class N1_9; I1_9 *a_9; class N1_9 *b_9; N1_9 *c_9; };
 class N1_9 { L1_9 *l1_9; }; class I1_9 { N1_9 n_9; };
namespace n1_10 { class A2_10 { friend class B2_10; int v_10; public: A2_10() : v_10(1) { } }; class B2_10 { public: int g_10(A2_10 a_10) { return a_10.v_10; } }; }
 int r_10() { n1_10::A2_10 a_10; n1_10::B2_10 b_10; return b_10.g_10(a_10); }
template <class T_11> class T1_11; template <class T_11> class T2_11 { friend class T1_11<T_11>; friend class O1_11; T_11 v_11; }; template <class T_11> class T1_11 { T2_11<T_11> *n_11; };
 class O1_11 { int g_11(T2_11<int> &t_11) { return t_11.v_11; } };
 T1_11<int> t_11;
struct O2_12 { class I2_12; friend class I2_12; class I2_12 { }; I2_12 i_12; friend struct Z1_12; struct Z1_12 { int k_12; }; Z1_12 z_12; };
 O2_12 o_12;
 O2_12::Z1_12 z_12;
struct O3_13 { void f2_13(); int m2_13; static int f3_13(); struct I3_13 { void g1_13() { f2_13(); m2_13 = 1; f3_13(); } static void g2_13() { f2_13(); } }; };
struct A_14 { int v_14; friend int f6_14(A_14); int g_14() { return f6_14(*this); } A_14 m1_14(); int h_14() { return f6_14(m1_14()); } };
int f6_14(A_14) { return 1; }
struct A_15 { int v_15; friend int f6_15(A_15); int g_15() { return f6_15(*this); } A_15 m1_15(); int h_15() { return f6_15(m1_15()); } };
struct A_16 { int v_16; friend int f6_16(A_16); }; A_16 m2_16(); int g_16() { return f6_16(m2_16()); }
int f6_16(A_16 a_16) { return a_16.v_16; }
