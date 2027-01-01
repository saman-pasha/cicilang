// every error of the members of a class nested in another, each said
struct Outer_1 {
 struct S_1 { int a_1; int a_1; }; };
struct Outer_2 {
 struct S_2 { void f_2(); void f_2(); }; };
struct Outer_3 {
 struct S_3 { int f_3(); void f_3(); }; };
struct Outer_4 {
 struct S_4 { S_4(); S_4(); }; };
struct Outer_5 {
 struct S_5 { ~S_5(int); }; };
struct Outer_6 {
 struct S_6 { virtual S_6(); }; };
struct Outer_7 {
 struct S_7 { void f_7() const { a_7 = 3; } int a_7; }; };
struct Outer_8 {
 struct S_8 { int f_8() { return 1.5 % 2; } int g_8() { return nosuch; } }; };
struct Outer_9 {
 struct B_9 { virtual void f_9(); }; struct S_9 : B_9 { void f_9() override; int g_9() override; }; };
struct Outer_10 {
 struct S_10 { S_10(int); }; struct U_10 { S_10 s_10; U_10() { } }; };
struct Outer_11 {
 struct S_11 { private: int a_11; }; struct U_11 { int f_11(S_11 *s_11) { return s_11->a_11; } }; };
struct Outer_12 {
 struct S_12 { int f_12(int); }; struct U_12 { int g_12(S_12 s_12) { return s_12.f_12(); } int h_12(S_12 s_12) { return s_12.f_12("a"); } }; };
struct Outer_13 {
 struct S_13 { int a_13 : 40; int b_13 : -1; float c_13 : 3; }; };
struct Outer_14 {
 struct S_14 { S_14 &operator=(const S_14 &) = delete; }; struct U_14 { void f_14(S_14 a_14, S_14 b_14) { a_14 = b_14; } }; };
struct Outer_15 {
 struct S_15 { void f_15() { this = 0; } void g_15() { return 3; } int h_15() { return; } }; };
struct Outer_16 {
 struct S_16 { int f_16() { int x_16 = "a"; int *p_16 = 3; return *x_16; } }; };
struct Outer_17 {
 struct S_17 { typedef int T_17; T_17 *f_17(T_17 t_17) { return t_17; } }; };
struct Outer_18 {
 struct S_18 { enum E_18 { A_18, B_18 }; E_18 f_18() { return 3; } int g_18(E_18 e_18) { switch (e_18) { case A_18: case A_18: return 1; } return e_18.x_18; } }; };
struct Outer_19 {
 struct S_19 { static int f_19() { return a_19; } int a_19; }; };
struct Outer_20 {
 struct S_20 { S_20(int) : b_20(3) { } int a_20; }; };
struct Outer_21 {
 struct S_21 { S_21(int) : a_21("x") { } int a_21; }; };
struct Outer_22 {
 struct S_22 { int a_22; explicit operator int(); }; struct U_22 { int f_22(S_22 s_22) { return s_22; } }; };
struct A_23 { int m_23; int h_23(); struct I_23 {
 int f_23() { return m_23; }
 int g_23() { return h_23(); }
 int g2_23() { return m_23; } }; };
struct B_24 { int m_24; }; struct A_24 : B_24 { struct I_24 {
 int f_24() { return m_24; }
 int g_24() { return m_24; }
 int g2_24() { return 1 + m_24; } }; };
struct B_25 { int m_25; }; struct A_25 : B_25 { struct I_25 {
 int f_25() { return nosuch; }
 int g_25() { return m_25; }
 int g2_25() { return 1 + m_25; } }; };
struct B_26 { int h_26(); }; struct A_26 : B_26 { struct I_26 {
 int f_26() { return h_26(); }
 int g_26() { return h_26() + 1; } }; };
struct B_27 { int h_27(int); int m_27; }; struct A_27 : B_27 { struct I_27 {
 int f_27() { return h_27(1); }
 int g_27() { return m_27 + h_27(1); } }; };
struct Outer_28 {
 struct B_28 { virtual void f_28(); };
 struct S_28 : B_28 { void f_28() override;
 int g_28() override; }; };
struct Outer_29 {
 struct B_29 { virtual int f_29() final; };
 struct I_29 { struct S_29 : B_29 {
 int f_29(); }; }; };
void w_30() {
 struct B_30 { virtual void f_30(); };
 struct S_30 : B_30 { void f_30() override;
 int g_30() override; }; }
struct Outer_31 {
 struct B_31 final { };
 struct S_31 : B_31 { }; };
struct Outer_32 {
 struct B_32 { virtual void f_32() = 0; };
 struct S_32 : B_32 { }; struct T_32 : B_32 { void f_32() override { } }; T_32 t_32; S_32 *p_32; }; void g_32() { Outer_32::S_32 s_32; Outer_32::T_32 t_32; }
struct Outer_33 {
 struct B_33 final { };
 struct S_33 : B_33 { }; };
namespace n_34 { struct B_34 final { }; }
struct S_34 : n_34::B_34 { };
struct B_35 final { };
struct S_35 : B_35 { };
