// A constructor's initializers and a member's declaration that the parse leaves (1.6.214).
struct A_1 { int k_1; A_1() : k_1(3); };
struct A_2 { int k_2; A_2() : k_2(3) int j_2; };
struct A_3 { int k_3, j_3; A_3() : k_3(3) j_3(4) { } };
struct A_4 { int k_4; A_4(); }; A_4::A_4() : k_4(3);
struct A_5 { int k_5; A_5(); }; A_5::A_5() : k_5(3) int j_5;
struct A_6 { int k_6; A_6() : { } };
struct A_7 { int k_7; A_7() : k_7 { } };
struct A_8 { int k_8; A_8() : k_8() { } };
struct A_9 { int k_9; A_9() : k_9 = 3 { } };
struct A_10 { int k_10; A_10() : 3 { } };
struct A_11 { int k_11; A_11() : k_11(3), { } };
struct A_12 { int k_12; A_12() k_12(3) { } };
struct A_13 { int f_13() : k_13(3) { return 3; } int k_13; };
struct A_14 { int k_14; void f_14() k_14 = 3; };
struct A_15 { int f_15() const { return 3; } int g_15() cnst { return 3; } };
