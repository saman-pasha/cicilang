// every error of the members of a class of a block, each said
void wrap_1() {
 struct S_1 { int a_1; int a_1; }; }
void wrap_2() {
 struct S_2 { void f_2(); void f_2(); }; }
void wrap_3() {
 struct S_3 { int f_3(); void f_3(); }; }
void wrap_4() {
 struct S_4 { S_4(); S_4(); }; }
void wrap_5() {
 struct S_5 { ~S_5(int); }; }
void wrap_6() {
 struct S_6 { virtual S_6(); }; }
void wrap_7() {
 struct S_7 { int f_7() { return 1.5 % 2; } int g_7() { return nosuch; } }; }
void wrap_8() {
 struct S_8 { const int c_8; S_8() { } }; }
void wrap_9() {
 struct S_9 { int &r_9; S_9() { } }; }
void wrap_10() {
 struct B_10 { virtual void f_10() = 0; }; struct S_10 : B_10 { }; struct U_10 { S_10 s_10; }; }
void wrap_11() {
 struct B_11 { virtual void f_11(); }; struct S_11 : B_11 { void f_11() override; int g_11() override; }; }
void wrap_12() {
 struct S_12 { S_12(int); }; struct U_12 { S_12 s_12; U_12() { } }; }
void wrap_13() {
 struct S_13 { private: int a_13; }; struct U_13 { int f_13(S_13 *s_13) { return s_13->a_13; } }; }
void wrap_14() {
 struct S_14 { int f_14(int); }; struct U_14 { int g_14(S_14 s_14) { return s_14.f_14(); } int h_14(S_14 s_14) { return s_14.f_14("a"); } }; }
void wrap_15() {
 struct S_15 { int a_15 : 40; int b_15 : -1; float c_15 : 3; }; }
void wrap_16() {
 struct S_16 { S_16 &operator=(const S_16 &) = delete; }; struct U_16 { void f_16(S_16 a_16, S_16 b_16) { a_16 = b_16; } }; }
void wrap_17() {
 struct S_17 { void f_17() { this = 0; } void g_17() { return 3; } int h_17() { return; } }; }
void wrap_18() {
 struct S_18 { int f_18() { int x_18 = "a"; int *p_18 = 3; return *x_18; } }; }
void wrap_19() {
 struct S_19 { typedef int T_19; T_19 *f_19(T_19 t_19) { return t_19; } }; }
void wrap_20() {
 struct S_20 { static int f_20() { return a_20; } int a_20; }; }
void wrap_21() {
 struct S_21 { S_21(int) : b_21(3) { } int a_21; }; }
void wrap_22() {
 struct S_22 { S_22(int) : a_22("x") { } int a_22; }; }
void wrap_23() {
 struct S_23 { int a_23; explicit operator int(); }; struct U_23 { int f_23(S_23 s_23) { return s_23; } }; }
struct Outer_24 { void wrap_24() {
 struct S_24 { private: int a_24; }; struct U_24 { int f_24(S_24 *s_24) { return s_24->a_24; } }; } };
struct Outer_25 { void wrap_25() {
 struct S_25 { typedef int T_25; T_25 *f_25(T_25 t_25) { return t_25; } }; } };
struct Outer_26 { void wrap_26() {
 struct S_26 { static int f_26() { return a_26; } int a_26; }; } };
struct Outer_27 { void wrap_27() {
 struct S_27 { int a_27; explicit operator int(); }; struct U_27 { int f_27(S_27 s_27) { return s_27; } }; } };
void f_28() {
 struct S_28 { int a_28; int g_28() { return a_28; } };
 S_28 s_28(1, 2); }
void f_29() {
 struct S_29 { S_29() { } int a_29; };
 S_29 s_29(1, 2); }
struct Z_30 { int k_30; void f_30() {
 struct S_30 { int a_30; int g_30() { return a_30; } };
 S_30 s_30(1, 2); } };
