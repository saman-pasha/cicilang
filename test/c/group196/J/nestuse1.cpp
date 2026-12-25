// a member of an enclosing class that a nested class's function names with no object
struct A_1 { int m_1; int h_1(); }; struct B_1 { int k_1; static int f_1() { return A_1::m_1; } };
struct A_2 { int m_2; int h_2(); }; struct B_2 { int k_2; static int f_2() { return A_2::h_2(); } };
struct A_3 { int m_3; int h_3(); }; struct B_3 : A_3 { int k_3; static int f_3() { return A_3::m_3; } };
struct A_4 { int m_4; int h_4(); }; struct B_4 : A_4 { int k_4; static int f_4() { return B_4::k_4; } };
struct A_5 { int m_5; int h_5(); }; struct B_5 { int k_5; int f_5() { return A_5::m_5; } };
struct A_6 { int m_6; int h_6(); }; struct B_6 { int k_6; int f_6() { return A_6::h_6(); } };
struct A_7 { int m_7; int h_7(); }; int f_7() { return A_7::h_7(); }
struct A_8 { int m_8; struct I_8 { int f_8() { return m_8; } }; };
struct A_9 { int m_9(); struct I_9 { int f_9() { return m_9(); } }; };
struct A_10 { int m_10; struct I_10 { static int f_10() { return m_10; } }; };
int m_11(int); struct A_11 { int m_11(); struct I_11 { int f_11() { return m_11(1); } }; };
int m_12; struct A_12 { int m_12; struct I_12 { int f_12() { return m_12; } }; };
struct A_13 { int m_13; struct I_13 { struct J_13 { int f_13() { return m_13 + sizeof(m_13); } }; }; };
struct A_14 { static int m_14; static int h_14(); enum { E1_14 }; struct I_14 { int f_14() { return m_14 + h_14() + E1_14; } }; };
struct B_15 { int m_15; int h_15(); }; struct A_15 : B_15 { struct I_15 { int f_15() { return m_15 + h_15(); } }; };
int h_16(); struct A_16 { int h_16(int); struct I_16 { int h_16(); int f_16() { return h_16(); } }; };
