// the faults of a nested and of a block's class before those of the functions after it, and a class of a member at fault that its uses know (1.6.214)
struct O1_1 { struct I1_1 { int q1_1(int a_1 = 1); int k1_1 = "a";
 int k2_1 = u2_1; int m_1() { return k1_1 + k2_1; } }; I1_1 i_1; int z_1() { return i_1.m_1(); } };
int r_1(O1_1 &o_1) { return o_1.i_1.k1_1 + o_1.i_1.u3_1 + o_1.i_1.q1_1(); }
void r_2() { struct I1_2 { int m1_2() { return u1_2; }
 int m2_2() { return "a"; }
 int k1_2; int m3_2() { return u2_2; } }; I1_2 x_2; x_2.m1_2(); }
void r_3() { struct I1_3 { int k1_3 = u1_3;
 int m2_3() { return "a"; } }; I1_3 x_3; x_3.m2_3(); }
void r_4() { struct I1_4 { void f1_4(int a_4 = u1_4) { }
 int m1_4() { return u3_4; } }; I1_4 x_4; x_4.m1_4(); }
