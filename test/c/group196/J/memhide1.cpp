// What a class's member hides, what a const object's member asks, and a member's words and initializers out of their places (1.6.214).
struct A_1 { static int g_1(int); }; static int A_1::g_1(int a_1) { return 3; }
struct A_2 { static int k_2; }; static int A_2::k_2 = 3;
struct A_3 { virtual void f_3(); }; virtual void A_3::f_3() { }
struct A_4 { explicit A_4(int); }; explicit A_4::A_4(int a_4) { }
struct A_5 { explicit operator int(); }; explicit A_5::operator int() { return 3; }
struct A_6 { virtual ~A_6(); }; virtual A_6::~A_6() { }
struct A_7 { void f_7(); }; void A_7::f_7() override { }
struct A_8 { static const int k_8 = 3; };
const int A_8::k_8 = 4;
struct B_9 { int k_9; }; struct A_9 : B_9 { A_9() : k_9(3) { } };
struct B_10 { int k_10; }; struct A_10 : B_10 { int j_10; A_10(); };
A_10::A_10() : j_10(2), k_10(3) { }
struct A_11 { int k_11; A_11(int) : k_11(3), A_11() { } A_11() { } };
struct A_12 { int k_12; A_12(int) : A_12(), k_12(3) { } A_12() { } };
struct A_13 { int k_13; A_13(int); A_13() { } };
A_13::A_13(int a_13)
  : A_13(),
    k_13(a_13) { }
struct A_14 { int k_14; void f_14(); void g_14() const { f_14(); } };
struct A_15 { int k_15; void f_15(int); void g_15() const { f_15(3); k_15++; } };
struct A_16 { int k_16; void f_16(); void g_16() const; };
void A_16::g_16() const { f_16(); }
struct A_17 { int k_17; void f_17(); void g_17() const { this->f_17(); } };
struct A_18 { virtual void f_18() final; };
struct B_18 : A_18 { void f_18(); };
struct A_19 { virtual void f_19() final; };
struct B_19 : A_19 { virtual void f_19() override; };
struct A_20 { virtual void f_20() final { } };
struct B_20 : A_20 { };
struct C_20 : B_20 { void f_20() { } };
struct B_21 { B_21(int); }; struct A_21 : B_21 { int k_21; A_21() : k_21(3) { } };
struct A_22 { int k_22; A_22(int a_22) : k_22(a_22, 3) { } };
struct B_23 { B_23(int); }; struct A_23 : B_23 { A_23() : B_23("x") { } };
struct B_24 { }; struct A_24 : B_24 { A_24() : B_24(3) { } };
struct A_25 { int a_25[2]; A_25() : a_25(3) { } };
struct A_26 { int a_26[2]; A_26() : a_26{1, 2, 3} { } };
struct A_27 { const char *p_27; A_27() : p_27(3) { } };
struct A_28 { int *p_28; A_28() : p_28("x") { } };
struct A_29 { int &r_29; A_29() : r_29(3) { } };
struct A_30 { static int s_30; A_30() : s_30(3) { } };
struct A_31 { void f_31(); A_31() : f_31(3) { } };
void f_32(); struct A_32 { void f_32(); void g_32() const { f_32(); } };
int f_33(int); struct A_33 { int f_33; int g_33() { return f_33(3); } };
struct A_34 { void f_34(); void f_34(int) const; void g_34() const { f_34(3); f_34(); } };
template <class T_35> struct A_35 { void f_35(); void g_35() const { f_35(); } }; void h_35(A_35<int> a_35) { a_35.g_35(); }
struct A_36 { void f_36(); auto g_36() const { return [this] { f_36(); }; } };
struct B_37 { void f_37(); }; struct A_37 : B_37 { void g_37() const { f_37(); } };
struct B_38 { void f_38(); }; struct A_38 : B_38 { }; void g_38(const A_38 &a_38) { a_38.f_38(); }
struct B_39 { void f_39(); }; struct A_39 : B_39 { }; void g_39(const A_39 *a_39) { a_39->f_39(); }
struct B_40 { void f_40(); }; struct A_40 : B_40 { }; void g_40(A_40 &a_40) { a_40.f_40(3); }
struct B_41 { void f_41(int *); }; struct A_41 : B_41 { }; void g_41(A_41 &a_41) { a_41.f_41(3); }
struct B_42 { void f_42(); }; struct A_42 : B_42 { void h_42() { this->f_42(3); } };
struct B_43 { void f_43(); }; struct A_43 : B_43 { }; struct C_43 : A_43 { }; void g_43(const C_43 &a_43) { a_43.f_43(); a_43.f_43(3); }
struct B_44 { void f_44(); }; struct A_44 : B_44 { }; void g_44(A_44 &a_44) { a_44.g_44(); }
struct B_45 { virtual void f_45(); }; struct A_45 : B_45 { void f_45(); void h_45() const { B_45::f_45(); } };
struct S_46 { void f_46(); }; void g_46(const S_46 &a_46) { a_46.f_46(3); }
struct S_47 { void f_47(int); }; void g_47(const S_47 &a_47) { a_47.f_47(); }
struct B_48 { void k_48(); }; struct A_48 : B_48 { int k_48; }; void h_48(A_48 a_48) { a_48.k_48(); }
struct B_49 { B_49 &operator=(int); }; struct A_49 : B_49 { }; void g_49(A_49 &a_49) { a_49 = 3; }
